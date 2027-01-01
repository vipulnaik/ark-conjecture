# Rivest–Vuillemin's question: mismatched endpoints without monotonicity

*Consolidated from `monotone-transitive-note.md` §5b, `chiral-graph-properties.md` §6 and `orbital-evasiveness-notes.md` §7.14. Those sections keep their worked details, Illies's 3 × 4 grid among them; this note keeps the current picture. Scripts and outputs are cited inline. `LONG_RUNS.md` (in `scripts/`) lists the runs that would settle the open cases.*

**The question.** Let a transitive group G act on N points, and let f be a G-invariant Boolean function on the subsets. Rivest and Vuillemin (1976) conjectured that **f(∅) ≠ f(X) forces f to be evasive**, i.e. to have decision-tree depth N. Their abstract calls this a "general conjecture" for which they "present evidence", and proves it at prime powers N by Sylow counting. Monotonicity is not assumed; with it, the question becomes the weakly symmetric ARK question of `monotone-transitive-note.md`.

The prime-power proof is the class-equation argument: orbits off the fixed set of a p-group come in multiples of p. Its generalisation fails much as "every finite group is nilpotent" fails. The question here is *which* composite degrees carry counterexamples, and why.

---

## 1. Status by degree

**Every degree up to 19 is now settled.** 14 was the last: it carries a counterexample under 2⁶:7, and so under its transitive subgroup 2³:7 (§4). **15 is the first odd degree known to carry a counterexample.**

| N | status | groups carrying a counterexample | source |
|---|---|---|---|
| prime powers | no counterexample (RV) | — | Rivest–Vuillemin |
| **6** | **counterexample**, the smallest | exactly one: A₄ = 2²:3 on the 6 edges of K₄ (eight functions, D = 5) | §2.1; `rv_search.c`, `rv6_a4.py` |
| **10** | **counterexample**; **complete** | exactly two: A₅ on the 10 pairs of [5], and 2⁴:5. The other 43 transitive groups admit none: 37 by counting, 6 by exact search. | §2.2, §2.3; `outputs/rv_degree10_exact.txt` |
| **12** | counterexample | Illies (ℤ/12 on a 3 × 4 grid, full group S₃ × D₄); also the composition of the N = 6 example | `monotone-transitive-note.md` §5b |
| **14** | **counterexample** | 2⁶:7 = T(14,21), hence also its transitive subgroup 2³:7 = T(14,6), a minimal survivor: f with f(∅) = 1, f(X) = 0, D = 13, not anti-self-dual. PSL(2,13) carries none (exact search). PSL(3,2), the last minimal survivor, is partly searched. Counting leaves 13 of 63 groups. This constructs the counterexample Lovász–Young assert. | §4 |
| **15** | **counterexample**, the first at an odd degree | 3⁴:5 = T(15,26): an anti-self-dual f with D = 14. A₅ = T(15,5), the other minimal survivor, is partly searched (anti-self-dual only; 14 of 256 cubes open, §4). Counting rules out 86 of the 104 groups. | §4 |
| 18 | counterexample (multiple of 6) | — | §2.4 |
| **21** | open | counting leaves 19 of 164; minimal survivors 3⁶:7 and PSL(3,4). Not searched. | §4 |
| multiples of 6, 10 or 15 | counterexample | composition | §2.4 |

**Graph-shaped versions** (G = S_n or A_n on pairs, or on arcs):
- **Ordinary graph properties:** none on n ≤ 5 vertices (n = 4 exhaustively; n = 5 by Adamaszek, whose unique non-evasive property has matched endpoints). n = 7: none, by counting. **n = 6 and n = 11 are open**; n = 6 resisted about 5 hours of search (`orbital-evasiveness-notes.md` §7.14).
- **Chiral graph properties (A_n):** counterexamples at **n = 4** (the A₄ one above) and **n = 5** (254 of them, §2.2). n = 6 is open.
- **Digraphs (S_n on arcs):** none at n = 3. **n = 4 is open**, and parked. The K = 8 split (218 complete classes; `outputs/split_grp_arcs4_S4.txt_k8.ledger`, log `outputs/split_arcs4_S4.log`) has only 64 live cubes, those with the singleton in and the co-singleton out; the other 192 are INFEASIBLE at once. Of the 64, 12 are INFEASIBLE in about 2 s each, and **52 are UNKNOWN**: 18 at 3,600 s and 34 at 60 s. The two limits reflect the run settings when each cube came up (the run was restarted at 60 s), not a difference between the cubes. The 34 are presumed hard because the timing was bimodal: in the 3,600 s pass nothing settled between about 2 s and the limit. That was not checked for those 34 cubes. The 52 are all 32 cubes with class 30 in P and 20 of the 32 with it out, and no smaller conjunction of split values isolates them. Bimodal timing with most of the live search hard is the same signature as PSL(3,2) at degree 14 (§4), so it was not sub-split.
- **Directed chiral (A_n on arcs):** n = 3 has one, but A₃ is not transitive on arcs there, so it doesn't count. n = 4 is open.

---

## 2. The known counterexamples

### 2.1 Degree 6: A₄ on the edges of K₄

Take the three opposite-edge pairs as P₀, P₁, P₂ in a cyclic order. Then F consists of:
- ∅;
- the 6 points;
- the 12 two-sets other than the opposite pairs;
- the 4 triangles of K₄ (the stars, the other four transversals, are excluded);
- each opposite pair together with either point of the cyclically preceding pair (6 sets);
- the 3 unions of two opposite pairs.

That is 32 sets, with signed count 1 − 6 + 12 − 10 + 3 = 0 and depth D = 5.

- **Not monotone.**
- **Neither Sylow subgroup of A₄ is transitive**, so RV's counting does not reach it.
- **The chirality is essential.** S₄ on the same 6 points, and every other transitive group of degree 6, admits none.
- **In graph language** it is a chiral graph property on 4 vertices.
- We have not found this example in the literature, which cites Illies's degree 12 as *the* counterexample.

### 2.2 Degree 10, first group: A₅ on pairs, the chiral graph properties on 5 vertices

There are exactly **254** non-evasive A₅-invariant properties with f(∅) = 1, f(K₅) = 0. The enumeration is complete. Every one has D = 9, checked by an exact depth computation (`depth_verify.py`).
- They form 127 mirror pairs, none of them mirror-invariant (`outputs/rv_chiral5_all.txt`). Their 1-sets have 232 to 792 labelled graphs.
- **18 are anti-self-dual**, f(Ḡ) = 1 − f(G). In 4 of those, f = 1 on every disconnected graph and makes a chiral choice on the pairs {G, Ḡ} with both connected (`chiral-graph-properties.md` §6).

### 2.3 Degree 10, second group: 2⁴:5

2⁴:5 is the even-weight part of C₂ ≀ C₅, acting on 10 points in 5 blocks of 2. It has at least 54,816 counterexamples; enumeration was stopped at 500 s with more remaining. A 632-set example is in `outputs/rv_degree10_exact.txt`. The degree-6 example belongs to the same family: A₄ = 2²:3.

### 2.4 Composition

If f is a counterexample on k points under G, then f(AND(B₁), …, AND(B_k)) on blocks of size m is a counterexample on km points under G ≀ S_m, with D ≤ D(f)·m. Applying a mismatched outer function to copies of f also works. Hence every multiple of 6, of 10 and of 15 carries one (at 15, D(f) = 14, so D ≤ 14m < 15m). At 12 both compositions were checked: D = 10.

---

## 3. The mechanism: one congruence, and chirality

Every known counterexample works the same way.

**The q-cycle congruence.** Let g be an element of prime order q, and suppose its fixed sets (unions of its orbits) form two "middle" classes Y and Y′ of odd size, swapped by something outside G but identified by nothing inside G. Then non-evasiveness gives
**f(∅) − f(Y) − f(Y′) + f(X) ≡ 0 (mod q)**, and since the left side is at most 2 in absolute value, it is 0. **So mismatched endpoints force f(Y) ≠ f(Y′)**: f must split a pair of sets that are "mirror images".

- **A₅ on pairs (q = 5).** Y, Y′ are the two pentagons, which are complements of each other and swapped by x ↦ 2x, an odd permutation. All 254 examples take exactly one hand of the pentagon. Under S₅ the two are identified, which is why no graph property on 5 vertices works.
- **2^{q−1}:q on 2q points (q = 3, 5).** Y, Y′ are the two transversal classes (one point from every block), split by side parity. A single block flip swaps them, so the full C₂ ≀ C_q never carries a counterexample, and only its even half can. Checked on all 4 examples at q = 3 and 300 at q = 5.
- **Groups with a regular C_{3p}, p ≥ 5 prime,** cannot do this. The element of order p has three orbits, which the cycle permutes cyclically, so f(∅) − 3a + 3b − f(X) ≡ 0 (mod p), where a and b are f on one orbit and on two. With mismatched endpoints this needs 3(b − a) ≡ ±1 (mod p) with |b − a| ≤ 1, which is impossible. This rules out every group with a regular cyclic subgroup at 15 and 21, and is the same argument as for graph properties at n = 7. For more than three orbits the corresponding equation has more freedom; that case was not analysed.

**A second chirality** shows up for 2^{q−1}:q. Requiring f to depend only on the block counts (#0, #1, #2), or to be invariant under reversing the cyclic order of the blocks, is INFEASIBLE at both q = 3 and q = 5 (`rv_wreath_ties.py`). This matches 2⁴:D₁₀ admitting no counterexample.

**Is this mechanism a criterion? No, at least not element by element.** The natural guess is that G carries a counterexample iff some element of prime order has fixed-set classes paired so that G does not fuse them, which would replace search by a fusion computation. Tested on every group that survives counting at degrees 6 and 10 (`rv_element_congruences.py`): in all 9, including the 6 degree-10 groups with no counterexample, **every prime-order element's congruence, taken alone, admits mismatched endpoints**.
- The groups that fail do so through interactions between several congruences and the balance conditions. Counting through four levels of the tree (§4) does not capture those either.
- So any theory that predicts the answer without search must see more than single-element fusion.

**An empirical pattern instead.** At degrees 6 and 10, **the groups carrying counterexamples are exactly the minimal survivors** (A₄; A₅ and 2⁴:5). Every surviving proper overgroup carries none. One direction is automatic: an example under G is one under each transitive subgroup. The content is the other direction: every minimal survivor carries one.
- With only two degrees of evidence this is a guess, not a rule.
- If it held at 15, **degree 15 would carry a counterexample** (under A₅ or 3⁴:5). That is the opposite of what the nilpotent-number analogy suggests, so the 15 runs test one guess against the other.
- **Outcome: the pattern wins.** 3⁴:5 carries a counterexample (§4), so the nilpotent-number analogy fails at 15. Whether A₅ also carries one is open; the pattern predicts it does.

**Two cheap necessary facts:**
- **Balance.** Every subcube a non-evasive tree reaches has signed count 0.
- **Sensitivity.** D ≥ s(f), so no point is sensitive to every coordinate. Under a transitive group, this forces f(singleton) = f(∅) and f(co-singleton) = f(X).

---

## 3a. The nm ladder: the μ\*-type quantities without monotonicity

`orbital-evasiveness-notes.md` §7.14 has the basic facts: a non-evasive f is balanced, and for a p-subgroup H, Σ over H-invariant inputs of (−1)^{|x|} f(x) ≡ 0 (mod p). This section organises those facts into a ladder with the same shape as the monotone one (`threshold-beyond-mu.md` §1), and records its values for graph properties at small n. Scripts: `nm_ladder.py`, `nm_exhaustive.py`, `nm_values.py`, `nm_skipped8.py`; outputs `outputs/nm_*.txt`.

**Normalisation.** f is G-invariant with **f(∅) = 1**, replacing f by 1 − f if needed; this preserves non-evasiveness. The normalisation matters for reading existence statements. The scorpion property excludes ∅, so the f to study is "not a scorpion". Read without the flip, scorpions look like a counterexample to "some nonempty H-fixed graph is true"; with it, every circulant is true, since a regular graph is never a scorpion, and the statement holds as fully as it can. For odd p the congruences themselves do not depend on the normalisation: every H-orbit on the coordinates has odd size, so the all-ones assignment contributes Π(1 + (−1)^{|O|}) = 0, and f and 1 − f satisfy the same congruence up to sign. For p = 2 they can differ.

**No endpoint hypothesis.** Every rung below is a statement about every non-evasive f, whatever f(K_n) is. With mismatched endpoints a rung strong enough gives a contradiction. With matched endpoints it gives structure: which H-fixed graphs can be true together.

**The parallel with `threshold-beyond-mu.md`.** The ladder below is built rung for rung on the monotone one, with p-groups and congruences in place of Oliver groups and χ:

| monotone (`threshold-beyond-mu.md`) | nm (this section) |
|---|---|
| μ\* (least orbital of an Oliver group) | μ\*_nm (least orbit of a p-group) |
| μ\*_cyc (one normaliser element cycling the orbitals) | μ\*_{nm,cyc} (one normaliser element fusing the classes) |
| μ\*_N^fpf, μ\*_{N\*}, μ\*_χ | μ\*_{nm,N}, μ\*_{nm,N\*}, μ\*_{nm,iso} |
| M\*_OCR (every Oliver group's χ condition at once) | M\*_{nm,CR} (every p-group's congruence at once) |
| collapsibility | hereditary balance |
| M\*_NE | M\*_{nm,NE} |

The empirical picture repeats too. The fusion rungs coincide on every maximiser computed (cyc = N = N\* = iso), and the one separation found inside them is at a group with fixed points: here C₅ with 5 fixed points, where cyc < N. That parallels μ\*_cyc matching the *fixed-point-free* N\* level on the monotone side (`threshold-beyond-mu.md` §6). Unlike the monotone side, the iso rung has an all-n theorem: it depends only on p (the class-size lemma below), and μ\*_nm ≤ μ\*_{nm,iso} ≤ max(3μ\*_nm, polylog). For the cyc, N and N\* rungs themselves, proofs cover particular families only, as there: C_p at prime p, and Turner's theorem.

**The rungs.** For a p-subgroup H ≤ G (p ranging over all primes) and a fusion level X:
- **μ\*_nm(n)** = max over H of H's least orbit on the coordinates. A non-evasive f has a true nonempty H-fixed set, so a true set of size ≥ μ\*_nm. Like μ\*, this rung is monotone in f, so its max–min and min–max agree.
- **μ\*_{nm,X}(n)** = max over H of m_X(H), the least e_max of an f that satisfies H's congruence and is constant on the X-classes of H-fixed sets. The levels are: no fusion; **N**, the orbits of N_G(H); **N\***, the stabiliser of H's orbit partition; **iso**, the G-orbits (for graphs, isomorphism classes). Each is legitimate because f is G-invariant. iso is everything one H can see.
- **μ\*_{nm,cyc}(n)** = max over H and one element σ ∈ N_G(H) of the value with fusion by ⟨σ⟩ alone. This is the analogue of μ\*_cyc, whose proviso asks for one element of the normaliser that permutes orbitals cyclically.
- **M\*_{nm,CR}(n)**: one f passes every H's congruence at once (min–max). CR is for *congruence-resistant*: this is the nm analogue of the monotone M\*_OCR (Oliver-χ-resistant), but the groups are p-groups rather than Oliver groups, and the condition is a congruence rather than an Euler characteristic. **M\*_{nm,CR+bal}**: with exact global balance as well.
- **M\*_{nm,NE}(n)** = min e_max over non-evasive f. **Rivest–Vuillemin at (n, G) is M\*_{nm,NE} = N**, the analogue of "ARK at n is M\*_NE = C(n,2)".

The chain is μ\*_nm = μ\*_{nm,none} ≤ μ\*_{nm,cyc} ≤ μ\*_{nm,N} ≤ μ\*_{nm,N\*} ≤ μ\*_{nm,iso} ≤ M\*_{nm,CR} ≤ M\*_{nm,CR+bal} ≤ M\*_{nm,hered} ≤ M\*_{nm,NE}. The first equality is proved below. Here M\*_{nm,hered} is hereditary balance (balance on the subcubes of a query-tree prefix), the analogue of collapsibility.

**How it differs from the monotone ladder.**
- *Exact balance sits on top of every p-group rung.* Sets not fixed by H fall into orbits of size a positive power of p, so Σ over Fix(H) ≡ σ(f) (mod p), and σ(f) = 0 implies every congruence. In the monotone ladder the trivial group's rung G\* is incomparable with the Oliver rungs, because trivial-top Oliver groups give *exact* χ = 1 through the cyclic layer. Here there is no cyclic layer, so the nm rungs form a chain.
- *χ = iso.* Going from iso to χ in the monotone ladder adds the embedding relations through down-closure. Without monotonicity there is nothing to add.
- *At prime n, N = N\* = iso for H = C_n.* Turner (J. Combin. Theory 3 (1967) 136–145): two circulants Cay(ℤ_p, S), Cay(ℤ_p, S′) are isomorphic iff S′ = aS for a unit a, i.e. via the normaliser AGL(1, p).
- *The collapse target is matched endpoints, not triviality.* In the good cases the rungs force f(∅) = f(K_n). That class is rich: scorpions, Adamaszek's property at n = 5. So there is no full collapse. The rungs are necessary conditions, and "matched endpoints" does not imply non-evasive. The informative question is the weakest rung from which matched endpoints follow. On the mismatched slice every rung is empty in the good cases, which is the equality-all-the-way analogue of "nontrivial ∧ non-evasive = ∅".

**Which primes help: a counting race.** Leave out ∅ and K_n; a fusion level gives k middle classes with residues cᵢ (mod p). Mismatched endpoints survive iff some subset of the cᵢ sums to −1 (mod p). k residues typically cover ℤ/p once 2^k exceeds p, so forcing needs k at most about log₂ p. Small primes are hopeless: at p = 2, one class with an odd signed count already defeats the rung. What helps is a large p whose p-groups have few orbits on the coordinates: for graphs, p = n. For C_p at prime n the middle classes number about 2^{(p−1)/2}/((p−1)/2) — 1 at p = 5, 2 at p = 7, 6 at p = 11 (2⁶ > 11), 12 at p = 13 — so the single-group rungs force only at n = 5 and 7. There is no analogue of the bounded-cofactor number theory: without a cyclic layer, no group mixes primes, so only one prime's orbit structure counts at a time. The heuristic is checked through n = 13 below. For the groups that matter most it is now a theorem:

*Proposition (C_p does not force at prime p ≥ 11).* Let p = 2q + 1 be a prime with q ≥ 5, and let H = C_p act on K_p, or on K_{p+1} fixing one vertex. Then at every fusion level up to iso (so N, N\* and iso, by Turner) there is an f with f(∅) = 1 and f(K) = 0 satisfying H's congruence.

*Proof.* The H-fixed graphs are the circulants Cay(ℤ_p, S), with S a set of the q difference classes ±d. By Turner, the iso classes among them are the orbits of ℤ_p\*/{±1} ≅ C_q, acting regularly on the q difference classes. A circulant with |S| = 2 has 2p edges, so sign +1. Identifying the difference classes with ℤ/q, the 2-sets {0, 1} and {0, 2} lie in different orbits, each of size q, since q ≥ 5 and neither set is periodic. Let f be 1 on ∅ and on those two classes, and 0 on every other H-fixed graph. The signed count is 1 + q + q = p ≡ 0 (mod p). With one fixed vertex, the circulants on the other p vertices keep the same classes, and the new orbits (stars at the fixed vertex) are set to 0. ∎

At q = 3 (p = 7) there is only one orbit of 2-sets, and at q = 2 there is none; that is where forcing happens. The same count settles the other settings at prime n. *Directed:* the classes are orbits of ℤ_p\* on subsets of ℤ_p\*, and for p ≥ 5 the orbit of {1, 2} has size p − 1 and sign +1, so 1 + (p − 1) ≡ 0. Hence C_p never forces for digraphs at p ≥ 5, matching the computation at 5 and 7. *Chiral:* A_p-fusion is finer than iso, so non-forcing at iso carries over; chiral C_p can force only at p ≤ 7, and does at 7. What remains open is every other p-group, at n ≥ 8.

**Values for graph properties.** H runs over every nontrivial subgroup of a Sylow p-subgroup of S_n, for every p; every p-subgroup is conjugate to one of these. The exception is n ≥ 9, where only the cyclic groups of p-power cycle type and the Sylow subgroups of Young subgroups were run ("candidates").

| n | N | μ\*_nm | none | N | N\* | iso | CR | CR + bal | NE |
|---|---|---|---|---|---|---|---|---|---|
| 4 | 6 | 3 | 3 | 3 | 3 | 3 | 3 | 3 | 6 ᵃ |
| 5 | 10 | 5 | 5 | **10** | **10** | **10** | 10 | 10 | 10 |
| 6 | 15 | 5 | 5 | 6 | 6 | 6 | 6 | 6 | open |
| 7 | 21 | 7 | 7 | **21** | **21** | **21** | 21 | 21 | 21 |
| 8 | 28 | 7 | 7 | 7 ᵇ | 7 ᵇ | 7 | 7 ᵉ | 7 ᵉ | not known |
| 9 | 36 | 9 | 9 ᵉ | 9 ᵉ | 9 ᵉ | 9 ᵉ | 9 ᵉ | 9 ᵉ | not known |
| 10 | 45 | 9 | — | — | — | ≥ 10 ᶜ | — | — | not known |
| 11 | 55 | 11 | — | — | — | ≥ 22 ᶜ | — | — | open |
| 12 | 66 | 11 | — | — | — | ≥ 11 ᶜ | — | — | not known |
| 13 | 78 | 13 | — | — | — | ≥ 26 ᶜ | — | — | not known |

ᵃ Every graph property at n = 4 is evasive (`orbital-evasiveness-notes.md` §7.14), so NE = 6, while the rungs stop at 3: a gap between M\*_{nm,CR} and M\*_{nm,NE}, like the monotone M\*_OCR(6) = 9.
ᵇ Not computed directly; sandwiched between the no-fusion and iso values. At n = 8 the 20 subgroups with more than 16 orbits on pairs were run separately (`nm_skipped8.py`); each has value 1 with no fusion and 4 at iso (`outputs/nm_skipped8.txt`).
ᵉ By `nm_minmax8.py` (`outputs/nm_minmax_8_9.txt`), over every subgroup of every Sylow subgroup: some f with e_max = μ\*_nm passes all their congruences at once, with balance, and at n = 8 none with e_max 6 does. Since μ\*_nm is a lower bound for every rung, the whole row through CR + bal equals μ\*_nm. At n = 10 the subgroup enumeration of the Sylow 2-subgroup of S₁₀ did not finish in 25 minutes.
ᶜ Candidate groups only (the μ\*_nm column is exact by the formula below). The iso entry is the largest per-candidate iso value (`nm_iso_small.py`), so a lower bound for μ\*_{nm,iso}; no candidate forces matched endpoints. At 11 and 13 it is C_p's value 2p (see the paragraph on a formula for the fusion rungs).

**Exhaustive check of the single-group verdict** (`nm_exhaustive.py`, iso level, which covers N and N\*): at n = 4, 6 and 8 no p-subgroup forces matched endpoints; at n = 5 and 7 exactly one subgroup class does, C_n. At n = 4 and 6, all congruences together with exact balance still admit a mismatched solution. **A closed formula for μ\*_nm (graphs).** μ\*_nm(n) = max over f ∈ {0, 1} and primes p of w_p(n − f), where w_p(m) = p^{ν_p(m)} for odd p and w_2(m) = 2^{ν_2(m) − 1}. In words: the largest odd prime-power divisor of n or n − 1, or half the largest power of 2 dividing either, whichever is bigger.

*Proof.* Let H be a p-group with f fixed vertices. If f ≥ 2, the edge joining two fixed vertices is a single orbit, so take f ≤ 1. Let a be the smallest non-trivial vertex orbit. Every orbit is a power of p that is at least a, so a divides n − f, and a ≤ p^{ν_p(n−f)}. Choose x in an orbit A of size a.
- *Odd p.* H_x permutes A ∖ {x}, which has a − 1 ≡ −1 (mod p) points, in orbits of p-power size, so it fixes some y. The orbit of {x, y} then has size at most |H : H_x| = a.
- *p = 2.* The image of H on A is a transitive 2-group. Its centre acts semiregularly, so it contains an involution z with no fixed points on A. The images of {x, zx} are the edges {hx, z·hx}, at most a/2 of them.

For the matching lower bound, let C_{p^j} act as (n − f)/p^j regular cycles, with p^j = p^{ν_p(n−f)}. For odd p every edge orbit then has size p^j; for p = 2 the smallest is 2^{j−1}, from the antipodal edges. ∎

Values for n = 4, …, 22: 3, 5, 5, 7, 7, 9, 9, 11, 11, 13, 13, 7, 8, 17, 17, 19, 19, 7, 11. `nm_mu_formula.py` checks these by brute force over every cyclic p-group cycle type, which bears on the lower-bound side (`outputs/nm_mu_formula.txt`). The simpler rule "the largest prime power q with n − q ≤ 1" holds only when n or n − 1 is an odd prime power. It fails at n = 15, which has value 7 from C₇ on 14 points, and at n = 16, which has value 8 from C₁₆ and is the first case where p = 2 wins. In general μ\*_nm(n) ≤ n, with equality iff n is an odd prime power, and the value is at most about n/2 unless n or n − 1 is an odd prime power. Both halves of the formula are in Lean (below).

**Lean status (`NMLadder`).** The structural core and the lower bounds are proved. Evasiveness is abstract, with one hypothesis `HypRV`: a non-evasive property is balanced.
- **The fixed-point congruence (`fixed_congr`).** For a p-group H and an H-invariant property, the signed count over all graphs is ≡ the count over the H-fixed graphs (mod p). Hence balance implies every p-group congruence (`congr_of_balanced`).
- **The rungs and the chain.** Each rung is defined at one H with fusion group K (`mRung`), and K-monotonicity gives none ≤ N ≤ N\* ≤ iso, with N ≤ N\* proved (`normalizer_le_nStar`). The cyc rung (fusion by ⟨σ⟩, best σ ∈ N_G(H)) sits between none and N (`cycRung`, `cyc_between`). The maxima over nontrivial p-groups give μ\*_nm = μ\*_{nm,none} ≤ μ\*_{nm,N} ≤ μ\*_{nm,N\*} ≤ μ\*_{nm,iso} (`muChain`).
- **The upper rungs.** μ\*_{nm,iso} ≤ e_max of any property passing every congruence (`muIso_le_of_congr`), of any balanced property (`muIso_le_of_balanced`), and under `HypRV` of any non-evasive property (`muIso_le_of_nonevasive`). Hereditary balance is not formalised.
- **The first rung.** m_none(H) is H's least edge orbit (`mRung_bot`).
- **The class-size lemma** (`classSize_congr`), and **m_iso(H) = m(p)** for every p-group H (`mRung_top`).
- **Lower bounds from the block groups.** One p^a-cycle per block gives every rung ≥ p^a for odd p, with or without a fixed vertex (`blocks_rung`, `cone_rung`, `muRung_ge_blocks`, `muRung_ge_cone`). So m(p) ≥ p^a (`mFull_ge_blocks`) and μ\*_nm ≥ p^a. For p = 2 the bound is 2^{a−1} (`blocks_rung_two`, `mFull_two_ge_blocks`, `cone_rung_two`, `muRung_ge_blocks_two`).
- **m(2) = 2^{a−1} exactly** on an odd number m of blocks of size 2^a, i.e. for n = m·2^a with m odd (`mFull_two_eq`). The upper half follows the argument above:
  - a nonempty fixed graph with at most 2^{a−1} edges is an antipodal matching Aᵢ (`fixed_small_eq_Aant`);
  - the Aᵢ are permuted by block swaps (`blockSwap_Aant`), so {∅} ∪ (the class of A₀) has 1 + m fixed members, even when m is odd (`mRung_two_le`).
- **The cone version (`mFullC_two_eq`):** m(2) = 2^{a−1} also at n = m·2^a + 1 (odd m, a ≥ 1).
- **The formula's upper half (`NMFormula`):** `leastOrbit_le_formula` gives, for each nontrivial p-group H, either two fixed vertices (least edge orbit 1) or f ≤ 1 fixed vertices with p^k ∣ n − f and least edge orbit ≤ p^k (odd p) or p^k/2 (p = 2). `muNm_le` turns this into μ\*_nm ≤ B for any B bounding those values. For p = 2 the Lean proof uses a degree count instead of the central involution: the edge orbits at x inside its vertex orbit A have degrees summing to |A| − 1, which is odd, and |A|·deg = 2|orbit| forces an odd degree to be 1.
- **The window argument (`NMWindow`):** `mFull_le_of_window` is the combinatorial core. Given disjoint iso-invariant classes avoiding ∅ with at most E edges, B + 1 of residue +u and A of residue −u (u ≠ 0 mod p), and A + B + 2 ≥ p, it gives m(p) ≤ E. `mFull_le_three_mul` gives m(p) ≤ 3p for p ≥ 29 under the named hypothesis `HypCirculant`, which supplies the level-p and circulant classes with their residues and counts (Turner per block, Lucas, Wilson, and the rotation-orbit counts on 2- and 3-subsets of ℤ/q). `window_count` is the arithmetic A + B + 2 ≥ p.
- **The orbit counts (`NMOrbits`):** the rotation-orbit counts are proved. Burnside gives |orbits| · q = |full j-subsets| (`card_orb_mul`). A non-full 2- or 3-subset is a coset of the unique subgroup of order 2, or of order 3, so there are at most q of them (`card_full_ge`). `HypCirculantOrb` indexes the classes by the orbits themselves, and `mFull_le_three_mul_orb` gives m(p) ≤ 3p for p ≥ 29 from it. So the hypothesis now holds only Turner per block and the Lucas and Wilson residues.
- **The residues (`NMWindow`):** proved through the fixed-point congruence (`res_of_fixed`). `HypCirculantCounts` assumes the structure only: orbit-indexed classes, disjoint and iso-invariant, whose members have p·s, 3p·s or 2p·s edges (s odd), each with exactly k·q members fixed by a p-group H (k prime to p). Every class, the level-p one included, is counted through its H-fixed members, so no cycle count, Lucas or Wilson is needed (`choose_lucas` is proved anyway). The residues come out as u = −kq ≡ k/2 and −u. `mFull_le_three_mul_counts` gives m(p) ≤ 3p·s for p ≥ 29, and `mFull_le_three_pow` the prime-power form m(p) ≤ 3p^a at s = p^{a−1}.
- **Not yet:** the fixed-member counts, i.e. Turner per block, which says which H-fixed graphs lie in which class; and the small-p scan (p ≤ 23).

**The fusion rungs: orbit arithmetic, not orbit size.** Through n = 9 the fusion rungs equal μ\*_nm except at the forcing cases and at n = 6; beyond that they separate again. `nm_iso_small.py` computes each group's iso value m_iso(H) with a growing edge budget: only H-fixed graphs with at most E edges enter, which makes it cheap. Results: `outputs/nm_iso_small_6_8.txt` (all subgroups of Sylow subgroups), `outputs/nm_iso_small_9_14.txt` (candidates). The groups that set the value:

| n | μ\*_nm | largest m_iso(H) | from |
|---|---|---|---|
| 6 | 5 | 6 | C₃+3, C₃ × C₃, and C₃ with three fixed points (p = 3) |
| 8 | 7 | 7 | C₇ |
| 9 | 9 | 9 | the 3-groups |
| 10 | 9 | **10** | C₅+5, C₅ × C₅ |
| 11 | 11 | **22** | C₁₁ |
| 12 | 11 | 11 | C₁₁ with a fixed vertex |
| 13 | 13 | **26** | C₁₃ |
| 14 | 13 | **14** | C₇+7, C₇ × C₇ |

**The mechanism.** μ\*_nm is about orbit *size*: a true set at least as large as the least orbit. m_iso(H) is about orbit *arithmetic*: the least edge budget at which the signed counts of the fixed classes can reach −1 (mod p). When every edge orbit of H has size divisible by p, every H-fixed graph has edge count divisible by p. Then m_iso(H) is a multiple of p, and it is kp for the least k at which the classes with at most kp edges can cancel the 1 from ∅. At prime p ≥ 11, C_p's only classes with p edges are the circulants with |S| = 1: one class, q of them, sign −1, and 1 − q ≢ 0. So k = 2, and **m_iso(C_p) = 2p exactly** (the Proposition's construction attains it). The n = 6 exception is the same effect at p = 3, and n = 10 and 14 are it at C_p acting with two cycles. A fixed vertex adds stars, which can cancel earlier: hence 11 at n = 12, not 22.

**Reading.** So there is no "same formula" for the fusion rungs. The natural candidate is μ\*_{nm,iso}(n) = max over p-groups H of the least kp, as above. That is a subset-sum question about the signed class counts at the first few edge levels, the counting race at small budgets, not a closed formula. In each case found, the maximiser is a group of large p with few cycles (C_p, C_p+p), where only one or two levels need computing. A proof of an exact value at all n would need those levels' class counts for every such group (circulants and their two-cycle analogues), plus a bound showing the small-p groups never exceed them. Both look feasible but fiddly; the first is Turner-type counting, the second the counting race. Through n = 9 the max–min and min–max values agree; at n = 10 the min–max M\*_{nm,CR} is now at least 10, not 9.

**The iso rung depends only on p.** *Lemma.* For a p-group H and an iso class X of graphs, the number of H-fixed graphs in X is ≡ |X| = n!/|Aut X| (mod p): X is an H-set, and its non-fixed points come in orbits of size a positive power of p. So for f constant on iso classes, H's congruence reads

  Σ_X (−1)^{e(X)} · |X| · f(X) ≡ 0 (mod p),

the same condition for every p-group H. Hence **m_iso(H) = m(p)** depends only on p, and μ\*_{nm,iso}(n) = max over primes p ≤ n of m(p). Here m(p) is the least E such that 1 plus the signed sizes of some classes with at most E edges is ≡ 0 (mod p). A class with |X| ≡ 0 contributes nothing; |X| ≢ 0 exactly when Aut X contains a Sylow p-subgroup P of S_n. So m(p) can be computed from P-fixed graphs alone (`nm_mp.py`). This explains every coincidence in the earlier tables: all p = 3 groups give 6 at n = 6, all p = 2 groups give 4 at n = 8, the 20 skipped n = 8 subgroups give 4, and m_iso(C_p) = 2p at prime p ≥ 11. It also simplifies the min–max rungs. Every congruence now constrains the same integer Σ_X (−1)^{e} |X| f(X), so **M\*_{nm,CR}** asks that it be ≡ 0 modulo the product of the primes ≤ n, and **M\*_{nm,CR+bal}** that it be exactly 0.

*The first level, when p divides n.* Let n = kp with 1 ≤ k < p, p odd. Then P = C_p^k acts on k blocks of size p, its edge orbits have size p (within a block) or p² (across blocks), and every P-fixed graph has a multiple of p edges. So m(p) ≥ p. The only P-fixed graphs with p edges are a single p-cycle class on one block plus isolated vertices: one iso class X, with |Aut X| = 2p·(n − p)!. By Lucas, C(kp, p) ≡ k, and by Wilson, (p − 1)! ≡ −1, so |X| = C(n, p)(p − 1)!/2 ≡ −k/2, and with sign (−1)^p = −1 it contributes k/2. Hence **m(p) = p iff k ≡ −2 (mod p)**, and otherwise m(p) ≥ 2p. This matches every case in the data: m(5) = 5 at n = 15 (k = 3) and at 40 (k = 8); m(7) = 7 at 35 (k = 5); m(p) ≥ 2p at n = p, 10, 21, 22, 26, 30, 33, 34 and 39. *The second level* (same setting, p ≥ 7 or k ≥ 2). Cross-block orbits have size p² > 2p, so the P-fixed graphs with 2p edges are of two kinds. One is two p-cycles on different blocks, a single class 2C_p, present when k ≥ 2. The other is a 4-regular circulant Cay(ℤ_p, {±a, ±b}) on one block. By Turner, the circulants form one class per orbit of the multiplier group on 2-sets of difference classes, that is, per rotation orbit of 2-subsets of ℤ/q with q = (p − 1)/2. There are ⌊q/2⌋ such orbits. Each has size q, except that when q is even one orbit ({0, q/2}) has size q/2. Counting P-fixed members, and using Lucas and Wilson for 2C_p, the residues (mod p) are:
- level p: k/2;
- 2C_p: k(k − 1)/8;
- each full circulant orbit: kq ≡ −k/2;
- the half orbit, if any: −k/4.

So **m(p) = 2p iff 0 lies in 1 + {0, k/2} + {−jk/2 : 0 ≤ j ≤ A} + {0, −k/4 if q even} + {0, k(k−1)/8 if k ≥ 2}**, with A the number of full orbits. `nm_level2p.py` checks this against all 23 cases (n, p) with n = kp, k < p, p ≥ 5, n ≤ 40, and it agrees with each (`outputs/nm_level2p_check.txt`). The one degenerate case is p = 5, k = 1: there the 4-regular circulant is K₅ itself, the full graph, and the rung forces. In this form the criterion is a window condition: since j runs over about p/4 consecutive values, the condition holds unless 2/k (mod p) falls outside a window of about a quarter of ℤ/p, shifted by the four optional terms. So it fails for a positive proportion of (k, p), and the third level is needed: n = 28 (p = 7, k = 4, m = 21) and n = 33 (p = 11, k = 3, m = 33). Each further level adds more classes with explicit residues, so m(p) = jp for the first level j at which the window condition holds. This is a computable rule, not a closed formula.

*The first level when p divides n − 1.* Let n = kp + 1 with 1 ≤ k < p, p odd. P fixes one vertex v, and its edge orbits are within a block (size p), across blocks (size p²) and from v to a block (size p). So again m(p) ≥ p. At p edges there are two classes. One is a p-cycle plus isolated vertices: C(kp + 1, p) ≡ k by Lucas, so its residue is k/2 as before. The other is the star K_{1,p} plus isolated vertices: |X| = n·C(n − 1, p) ≡ k, with sign −1, so its residue is −k. Hence **m(p) = p iff k ≡ 1, 2 or −2 (mod p)**: 1 − k, 1 − k/2 or 1 + k/2 is then 0. This matches all 25 such cases (n, p) with n ≤ 40, p = 3 included (`nm_level2p.py`): for example m(p) = p whenever n − 1 is an odd prime (k = 1), and at n = 16 (p = 5) and 36 (p = 7) through k ≡ −2, while n = 21, 22, 29, 34 and 40 need 2p. This is why n − 1 prime gives exactly p.

*A uniform bound: m(p) ≤ 3p for large p dividing n or n − 1.* Let n = kp or kp + 1 with 1 ≤ k < p, and let p ≥ 29. Use only three families:
- the level-p class (residue +k/2);
- the 4-regular circulant classes at level 2p (A of them, each −k/2);
- the 6-regular circulant classes Cay(ℤ_p, {±a, ±b, ±c}) at level 3p.

The last are one class per full-size rotation orbit of 3-subsets of ℤ/q. There are B of them, each with residue −kq ≡ +k/2 (sign −1, k·q P-fixed members), and the stars at the fixed vertex, when there is one, are not needed. The available sums are 1 + t·k/2 for every integer t in [−A, B + 1], and k/2 is a unit. So 0 is reached once A + B + 2 ≥ p. Since A ≥ q/2 − 1 and B ≥ (q − 1)(q − 2)/6 − 1/3, this holds when q² ≥ 12q, i.e. q ≥ 12, p ≥ 29 (the first prime with q ≥ 12). ∎

For p < 29 the window misses 29 pairs (p, k) (`nm_level3p_bound.py`, `outputs/nm_level3p_bound.txt`), and there the other classes have to help. Examples are 2C_p, 3C_p, stars, and C_p ∪ circulant across blocks. In the computed range they always do: n = 28 (p = 7, k = 4) has m(7) = 21 = 3p, and no value above 3p occurs to n = 40. So for every prime p ≥ 29 with p ∣ n(n − 1) and p² ∤ n(n − 1), m(p) ∈ {p, 2p, 3p}, decided by the explicit level-1 and level-2 criteria above. The rest of μ\*_{nm,iso}(n) comes from primes with p² ∣ n(n − 1) (so p ≤ √n), primes p < 29, and primes not dividing n(n − 1). In the data these contribute little, but no bound is proved for them. The computable rule, proved for the large primes and conjectured in general: μ\*_{nm,iso}(n) = max over p of m(p), where m(p) = jp is decided level by level from explicit Lucas, Wilson and Turner residues, with j ≤ 3 for p ≥ 29.

*The block rule, exactly.* For n = kp + r with r ∈ {0, 1} and k < p, every P-fixed graph with fewer than p² edges is a choice, per block, of a circulant connection set S, plus, when r = 1, whether the fixed vertex is joined to the block. Its iso class is the multiset of per-block types: S up to the multiplier group, acting on each block separately by Turner, together with the star bit. A class's residue is its sign times its number of P-fixed members, which is a product of a multinomial and the orbit sizes. `nm_blockrule.py` evaluates m(p) this way, level by level. It agrees with `nm_mp.py` on all 40 cases (n, p) with p ≥ 5 in the data, and it runs for any k < p without building graphs. Over every p from 5 to 23, every k < p and r ∈ {0, 1}, it gives **m(p) ≤ 3p**, the only exceptions being the forcing cases n = 5 and 7 (`outputs/nm_blockrule.txt`). With the window argument for p ≥ 29, and p = 3 checked directly (n ≤ 7), this proves:

*Proposition.* For every prime p and every n = kp + r with r ∈ {0, 1}, 1 ≤ k < p and n ∉ {5, 7}, m(p) ∈ {p, 2p, 3p}, and the block rule says which. (For p ≤ 23 the proof is the finite computation. One step is used but not written out: that two such graphs are isomorphic iff their type multisets agree. This is Turner per block, plus the fact that an isomorphism fixes the cone vertex and permutes components. It is confirmed against direct canonical forms on the 40 cases.)

*Primes not dividing n(n − 1): reduction to the fixed points.* Let r = n mod p, so 2 ≤ r ≤ p − 1. A Sylow p-subgroup P fixes exactly r points F. By the lemma and Lucas (C(n, s) ≡ C(r, s), which is 0 for r < s < p), only iso classes whose non-isolated part has at most r vertices contribute. The contribution of such a class is (−1)^e times the number of its labelled copies on F. So the congruence becomes

  1 + Σ over nonempty graphs H on F of (−1)^{e(H)} g([H]) ≡ 0 (mod p),

for an iso-invariant g on r-vertex graphs, and the complete graph on F is allowed (it is not K_n). Hence **m(p) depends only on (r, p)**, and m(p) ≤ M_bal(r), the least e_max of such a g with signed count exactly 0. `nm_fixedpts.py` gives M_bal(r) = 1, 3, 3, 10, 6, 21, 7, 9 for r = 2, …, 9 (`outputs/nm_fixedpts.txt`), the same numbers as the CR + bal row of the graph table. That is expected: it is the same balance question on r vertices, with r = 5 and 7 again needing the complete graph. The exact bound is weak; mod p is far more flexible. In the data to n = 40 every prime p ∤ n(n − 1) has m(p) ≤ 3. That does not persist. `nm_fixedpts_scan.py` scans all primes 5 ≤ p < 600 and all r, using the 45 classes with at most 5 edges (`outputs/nm_fixedpts_scan.txt`). The least E is 3 or 4 for most (p, r), and 5 for 53 of them. The 53 pairs that fail within 5 edges all have r = 5, where only graphs on 5 points count, and there m(p) ≤ M_bal(5) = 10. So **m(p) ≤ 10 for every prime p < 600 not dividing n(n − 1)**.

*There is no uniform O(1) bound.* Write m_F(r, p) for the reduced quantity. For fixed r and growing p, m_F(r, p) rises to M_bal(r) (`nm_fixedpts_r.py`, `outputs/nm_fixedpts_r.txt`):

| r | p = 11 | 101 | 1009 | 10007 | 100003 | M_bal(r) |
|---|---|---|---|---|---|---|
| 5 | 3 | 4 | 10 | 10 | 10 | 10 |
| 6 | 3 | 3 | 5 | 6 | 6 | 6 |
| 7 | 3 | 3 | 5 | 6 | 8 | 21 |
| 9 | 2 | 3 | 4 | 4 | 6 | 9 |

The reason is structural. With at most E edges the subset sums 1 + Σ are finitely many integers. None of them is 0 identically in r: each class term is a multiple of C(r, s) with s ≥ 2, which vanishes at r = 0 and 1, so the polynomial sum is 1 there. For p larger than all of them, only an exact zero counts, and that is M_bal(r). So the contribution of the primes not dividing n(n − 1) is min(M_bal(n mod p), a counting term). The counting term grows with p, heuristically like log p / log log p, until it is capped. Since Q(n) ≳ (log n)/2, which follows from n(n − 1) ∣ lcm(1, …, Q(n))², this contribution is heuristically o(Q(n)). *Proposition (the counting term).* Let p ∤ n(n − 1) and r = n mod p. Let A(s, e) be the number of unlabelled asymmetric graphs on s vertices with e edges and no isolated vertex. If s ≤ r and A(s, e) ≥ p − 1, then m(p) ≤ e.

*Proof.* With isolated vertices added, each such class has |X| = C(n, s)·s!, and Lucas gives C(n, s) ≡ C(r, s) (mod p). So every one of them contributes the same residue a = (−1)^e s!·C(r, s), and a ≢ 0 because s ≤ r < p. Choosing j of them gives 1 + ja, and j ≡ −a^{−1} (mod p) is available with 0 ≤ j ≤ p − 1. ∎

No subset-sum theorem is needed: the asymmetric graphs supply one residue with large multiplicity, as the circulants did in the window argument. Three facts give A(s, e) ~ C(C(s, 2), e)/s! once e/s − (log s)/2 → ∞:
- almost all labelled (s, e) graphs are asymmetric (Wright, *Asymmetric and symmetric graphs*, Glasgow Math. J., received 1972, Theorem 1, the Erdős–Rényi announcement);
- the number of unlabelled (s, e) graphs is then asymptotic to the labelled number divided by s! (Wright, *Graphs on unlabelled nodes with a given number of edges*, Acta Math. 126 (1971), whose range is s(log s + 2ω(s))/2 ≤ e ≤ C(s, 2) − s(log s + 2ω(s))/2 with ω → ∞);
- in the same range almost no (s, e) graph has an isolated vertex (Erdős–Rényi).

The hypotheses were read from the papers' opening pages and abstracts; the volume and pages of the Glasgow paper are still to be confirmed. Taking e ≈ s log s, log A(s, e) grows like s(log s)², so A(s, e) ≥ p as soon as s is of order log p/(log log p)², with e of order log p / log log p. Hence:
- if n mod p ≥ c·log p/(log log p)², then **m(p) = O(log p / log log p)**;
- otherwise m(p) ≤ M_bal(r) ≤ C(r, 2) = O((log p)²/(log log p)⁴).

Since p ≤ n and Q(n) ≥ (2 − o(1)) log n (because n(n − 1) divides lcm(1, …, Q(n))), the primes not dividing n(n − 1) contribute at most O((log n)²/(log log n)⁴) unconditionally. They contribute o(Q(n)) if M_bal(r) = O(r), which holds for r ≤ 9 and is what the conjecture itself predicts at r. This replaces the heuristic above with a proof, apart from the small-r cap. The constants are not computed. The smallest asymmetric graphs have 6 vertices, so the bound starts to bite only for p in the thousands, below which the direct scan applies.

*p = 2: an exact value.* Let 2^a ∥ n − r with r ∈ {0, 1} (so 2^a ∥ n(n − 1)), and write n − r = m·2^a with m odd. Take H = C_{2^a}^m on m blocks. Its edge orbits are the antipodal pairs of a block (size 2^{a−1}), the other within-block differences (size 2^a), the edges from the fixed vertex to a block (size 2^a) and the cross-block pairs (size 2^{2a}). So m(2) ≥ 2^{a−1}. At 2^{a−1} edges the only H-fixed graphs are the m antipodal matchings, all in the class 2^{a−1}K₂ plus isolated vertices. That class therefore has m ≡ 1 (mod 2) H-fixed members, and 1 + 1 ≡ 0. Hence **m(2) = 2^{a−1}**. This is exactly the 2-part of μ\*_nm, and it matches every m(2) in the data.

*The resulting theorem.* Combining this with the odd-prime Proposition (p^a ≤ m(p) ≤ 3p^a) and the counting term, and noting that μ\*_nm(n) = max(largest odd prime power dividing n(n − 1), half the largest power of 2 dividing it):

  **μ\*_nm(n) ≤ μ\*_{nm,iso}(n) ≤ max(3·μ\*_nm(n), O((log n)²/(log log n)⁴))**, for all n ∉ {3, 5, 7}.

The extra term is n^{o(1)}, so **μ\*_{nm,iso} has the same AL and AA exponents as μ\*_nm**, unconditionally. Given M_bal(r) = O(r) for small r, the bound sharpens to μ\*_{nm,iso} ≤ (3 + o(1))·μ\*_nm. *This condition is the exact-balance problem again.* Whenever M_bal(r) < C(r, 2), it equals M\*_{nm,CR+bal}(r), the CR + bal value for graphs on r vertices: allowing the complete graph only matters at e = C(r, 2). So "M_bal(r) = O(r)" and "M\*_{nm,CR+bal} is at the iso scale" are the same open question, one level down. Values: M_bal(r) = 1, 3, 3, 10, 6, 21, 7, 9, 10 for r = 2, …, 10 (`outputs/nm_fixedpts.txt`), and CR + bal = 11, 7, 8 at r = 12, 15, 16. These are at most r except at the forcing cases r = 5, 7, where the complete graph is needed. At primes r ≥ 11, M_bal(r) ≥ 2r, by the iso rung mod r. So Θ(r) is the right order, and a proof of O(r) is exactly a balanced-family construction at that scale, which is still open. Since only small r (r ≲ log n/(log log n)²) needs it, a much weaker bound would already do. For example, M_bal(r) = O(r(log r)^c) for some c < 2 would make the extra term o(Q(n)). The per-prime constant 3 is attained (m(11) = 33 at n = 33). The ratio μ\*_{nm,iso}/μ\*_nm itself reaches 2 at primes n ≥ 11 and 33/16 ≈ 2.06 at n = 33 in the data to n = 40.

*The per-prime picture, and a conjecture.* In all the data, m(p) ≤ 3·p^{ν_p(n(n−1))} for p ∣ n(n − 1) (and ≤ 3 otherwise to n = 40), outside the forcing cases. Equality holds at, for example, (28, 7) and (33, 11). This suggests

  μ\*_nm(n) ≤ μ\*_{nm,iso}(n) ≤ (3 + o(1))·Q(n) (conjectured),

with Q(n) the largest prime power dividing n(n − 1). Since μ\*_nm(n) ≥ Q(n)/2, this is a constant-factor sandwich, at most 6. The upper bound is now proved for every odd prime dividing n(n − 1) (the last Proposition). What remains is p = 2, where the data gives m(2) = 2^{a−1} at a power 2^a ∥ n(n − 1), like μ\*_nm's halving, and the small-r cap M_bal(r) in the term from primes not dividing n(n − 1). That term is proved to be O((log n)²/(log log n)⁴), and o(Q(n)) given M_bal(r) = O(r) (above).

*Every odd prime dividing n(n − 1), any cofactor.* Since m(p) does not depend on which p-group is used, the Sylow subgroup is not needed. Let p^a ∥ n − r with r ∈ {0, 1}, write n − r = m·p^a with p ∤ m, and take H = C_{p^a}^m on m blocks of size p^a (fixing the last vertex when r = 1). Each H-orbit on pairs has size p^a (within a block, or from the fixed vertex to a block) or p^{2a} (across blocks), so **m(p) ≥ p^a**. The graphs p^{a−1}·Cay(ℤ_p, S) on a block are unions of the H-orbits whose differences have valuation a − 1, optionally coned from the fixed vertex. They reproduce the prime-case block types, with k replaced by m and every edge count multiplied by p^{a−1}. Their iso classes contain no other H-fixed graphs, since an orbit of lower valuation creates components on at least p² vertices. So the block rule bounds m(p) ≤ p^{a−1}·(prime-case value at k = m), and it is exact when a = 1. The prime-case value depends on m only through m mod p, and the window argument needs only that m/2 is a unit. So:

*Proposition.* For every odd prime p with p^a ∥ n or p^a ∥ n − 1, and n ∉ {3, 5, 7}, **p^a ≤ m(p) ≤ 3p^a**. When a = 1 the block rule gives the exact value. For p ≥ 29 this is the window argument. For p ≤ 23 it is the finite scan over m mod p and r (`nm_blockrule_general.py`), whose largest level is 3, or 2 at p = 3 and 5. (The complete block p^{a−1}K_p is allowed unless a = 1 and n = p.) Against the data, all 78 cases (n, p) with n ≤ 40 and p odd dividing n(n − 1) agree (`outputs/nm_blockrule_general.txt`). In particular the bound is attained for a ≥ 2 at every case computed: 9 at n = 9, 50 at 25, 27 at 27, 18 at 18.

**Values through n = 40** (`outputs/nm_mp_4_40.txt`). μ\*_{nm,iso}(n), with the maximising p:

| n | 4 | 5 | 6 | 7 | 8 | 9 | 10 | 11 | 12 | 13 | 14 | 15 | 16 | 17 | 18 | 19 | 20 | 21 | 22 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| μ\*_nm | 3 | 5 | 5 | 7 | 7 | 9 | 9 | 11 | 11 | 13 | 13 | 7 | 8 | 17 | 17 | 19 | 19 | 7 | 11 |
| iso | 3 | forced | 6 | forced | 7 | 9 | 10 | 22 | 11 | 26 | 14 | 7 | 8 | 34 | 18 | 38 | 19 | 14 | 22 |
| p | 3 | 5 | 3 | 7 | 7 | 3 | 5 | 11 | 11 | 13 | 7 | 7 | 2 | 17 | 3 | 19 | 19 | 7 | 11 |

| n | 23 | 24 | 25 | 26 | 27 | 28 | 29 | 30 | 31 | 32 | 33 | 34 | 35 | 36 | 37 | 38 | 39 | 40 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| μ\*_nm | 23 | 23 | 25 | 25 | 27 | 27 | 29 | 29 | 31 | 31 | 16 | 17 | 17 | 9 | 37 | 37 | 19 | 13 |
| iso | 46 | 23 | 50 | 26 | 27 | 27 | 58 | 29 | 62 | 31 | 33 | 34 | 17 | 9 | 74 | 38 | 26 | 26 |
| p | 23 | 23 | 5 | 13 | 3 | 3 | 29 | 29 | 31 | 31 | 11 | 17 | 17 | 3 | 37 | 19 | 13 | 13 |

*Reading.* The iso rung tracks the arithmetic of n(n − 1), like μ\*_nm, and stays a vanishing fraction of C(n, 2). At every n computed it is at most 2n, with 2n attained at primes n ≥ 11 and at n = 25. Primes and odd prime powers are again at the top, though not uniquely: 2n at n = 25, against n at 9 and 27. A factor-2 sandwich μ\*_nm ≤ iso ≤ 2μ\*_nm, which the data through n = 32 suggested, fails at **n = 33**: μ\*_nm = 16 (from 32), while iso = 33 (from 11, at level 3p). So iso is not a constant multiple of μ\*_nm. It is governed by which multiple of each p ∣ n(n − 1) first lets the classes cancel ∅, as above. Compared with the monotone side: it is about a factor of n below the vertex-transitive bound μ\*_VT = n(q(n) − 1)/2 (the unconditional n log n bound), and far below μ\* itself. μ\* is Θ(n²) for all large n under (BCG-AL), and outside a density-zero set under (BCG-AA). Without either hypothesis it is still well above μ\*_VT: at least n^{5/4+o(1)} for all large n (Shparlinski) and n^{1.679} for almost all n (Baker–Harman, with Li's exponent). It is n^{2−ε} for almost all n given the claimed OpenAI and Bhargava results, i.e. AA-exponent 1. The full table of rungs is `arithmetic-of-density.md` §3.6. The exponents are made rigorous by the theorem below: μ\*_{nm,iso} has the same AL and AA exponents as μ\*_nm.

**The min–max rungs: simultaneity and exactness add nothing so far** (`nm_crbal.py`, `outputs/nm_crbal.txt`). In the class-size form, CR asks that S = 1 + Σ_X (−1)^e |X| f(X) be 0 modulo every prime ≤ n, and CR + bal that S = 0, over iso classes with at most E edges. Both are a single CP-SAT model each, with no subgroups.

| n | 8 | 10 | 12 | 15 | 16 |
|---|---|---|---|---|---|
| μ\*_{nm,iso} | 7 | 10 | 11 | 7 | 8 |
| M\*_{nm,CR} = M\*_{nm,CR+bal} | 7 | 10 | 11 | 7 | 8 |

Each entry is feasible at the stated E and infeasible at E − 1. So, through these n, the whole ladder from μ\*_nm up through CR + bal is μ\*_{nm,iso}(n) = max_p m(p). The monotone 2p and 3p theorems have no counterpart here: their gain came from subgraph closure (`burnside-ring-view.md` §7.5), which the nm ladder lacks. The remaining question is constructive: an explicit balanced family at the iso scale for every n.

*What the balanced solutions look like* (`SHOW=1 nm_crbal.py`, fewest true classes; `outputs/nm_crbal_solutions.txt`). At n = 8 the exact balance is

  1 + 105 (4K₂) − 168 (K_{1,5}) + 70 (K₄) − 8 (K_{1,7}) = 0.

At n = 10 it is

  1 − 1260 (K₄ minus an edge) + 90 (K_{1,8}) − 2800 (3K₃) − 14175 (K₂ + 2C₄) + 18144 (2C₅) = 0.

These are arithmetic coincidences among highly symmetric classes: stars, cliques, matchings, and disjoint copies of cycles (2C₅ is the C₅+5 class that sets m(5) = 10). They show no visible family. A general construction would most likely be existential rather than explicit. The number of classes with at most E edges grows much faster than the range of their sizes once E is of order Q(n). So subset sums should hit −1 exactly, once the congruences mod each p ≤ n are met by the classes the m(p) rule identifies. That is a heuristic, not a proof. Turning it into one needs an additive-combinatorics input (subset sums of the class sizes covering an interval) of a kind not yet attempted here. n = 11, 13 and 14 (budgets 22, 26 and 14) were not run; the class counts there run to hundreds of thousands.

**Where the separation happens: between no fusion and the first fusion.** `nm_fusion_levels.py` computes one cyclic group's value at each fusion level with the same growing budget. N is built from the cycles, and N\* is found by brute force over S_n at n ≤ 10. Output: `outputs/nm_fusion_levels.txt`.

| H, on n | none | cyc | N | N\* | iso |
|---|---|---|---|---|---|
| C₃+3, on 6 | 3 | 6 | 6 | 6 | 6 |
| C₃ with 3 fixed points, on 6 | 1 | 3 | 3 | 3 | 6 |
| C₅+5, on 10 | 5 | 10 | 10 | 10 | 10 |
| C₅ with 5 fixed points, on 10 | 1 | **5** | 10 | 10 | 10 |
| C₁₁, on 11 | 11 | 22 | 22 | = N (Turner) | 22 |
| C₁₃, on 13 | 13 | 26 | 26 | = N (Turner) | 26 |
| C₇+7, on 14 | 7 | 14 | 14 | not computed | 14 |

- **The no-fusion rung is always μ\*_nm.** *Proposition:* m_none(H) is H's least edge orbit, so μ\*_{nm,none}(n) = μ\*_nm(n) for every n. Let O be a least edge orbit, and let f be true on ∅ and on the graph O only. For odd p, |O| is odd, so the signed count is 1 − 1 = 0. For p = 2 the congruence is mod 2, so the sign does not matter and the count is 2 ≡ 0. No nonempty fixed graph is smaller than O. ∎
- **The jump happens at the first fusion, which one element already supplies.** Fusing by the normaliser is what groups the |S| = 1 circulants (or their two-cycle analogues) into one class of q graphs. That class cannot cancel ∅'s 1 by itself, so the budget doubles. In every case above, the group's value then stays the same up to iso, with one exception. C₃ with three fixed points goes 1 → 3 → 3 → 6: its normaliser cannot move the fixed triangle's edges onto edges between the cycle and the fixed points, but isomorphism can. That group is not the maximiser at n = 6 (C₃+3 is, at the N level), so the rung values themselves, as maxima over H, separate only at the first fusion. Through n = 7, the computed values agree: none = μ\*_nm, then N = N\* = iso.
- **cyc = N on every maximiser.** The mechanism needs only one element: a primitive-root multiplier, which permutes the q classes at the first edge level cyclically, just as μ\*_cyc's proviso asks for an element of N(Γ) that permutes R's orbitals cyclically. For C_p the image of N on the orbits is itself cyclic (order q), so cyc = N there trivially.
- **Fixed points.** The one group where cyc falls short is C₅ with 5 fixed points: cyc 5, N 10. Its N-value uses the multiplier on the 5-cycle together with permutations of the fixed points, and no single element provides both. This is the fixed-point effect from the parallel above: the fixed-point-free maximisers (C_p, C_p+p) see no gap. As maxima over H, cyc = N at every n computed, because the maximiser is fixed-point-free.
- **N\* never added anything** in these cases. Where N\* was computed (n = 6 and 10), it acts on H's edge orbits exactly as N does: the images have the same size, 12, 40 and 240.

**The iso rung for digraphs** (`nm_mp_dir.py`, `outputs/nm_mp_dir.txt`). The class-size lemma holds for any G-set, so m(p) again depends only on p, and can be computed from a Sylow subgroup acting on arcs. Let Q_dir(n) be the largest prime power dividing n or n − 1, with p = 2 included at full size.

| n | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 | 11 | 12 | 13 | 14 | 15 | 16 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Q_dir | 3 | 4 | 5 | 5 | 7 | 8 | 9 | 9 | 11 | 11 | 13 | 13 | 7 | 16 |
| μ\*_{nm,iso,dir} | forced | 4 | 10 | 5 | 14 | 8 | 18 | 10 | 22 | 11 | 26 | 14 | 14 | 16 |

The prediction holds through n = 16: Q_dir ≤ μ\*_{nm,iso,dir} ≤ 2Q_dir, with 2Q_dir at every prime n ≥ 5 and at n = 9. Only n = 3 forces. Three differences from graphs:
- **p = 2 is not halved:** m(2) = 2^a (8 at n = 8, 9; 16 at n = 16). Arc orbits of a 2-group have no antipodal halving, as in the directed μ\*_nm formula.
- **No forcing at n = 5, 7.** Directed C_p has p − 1 arc orbits that all give the same class, the directed p-cycle. That class contributes −k(p − 1) ≡ k for n = kp, so the first level works iff k ≡ −1 (mod p), and n = p always goes to 2p. The richer second level then always succeeds in the data, unlike graphs at p = 5, 7.
- **Constant 2 rather than 3, so far.** No directed value exceeds 2Q_dir to n = 16.

Not proved here: the directed analogue of the block rule and window argument. The first-level criterion above is the only directed statement proved.

**Other settings** (`nm_settings.py`; outputs `outputs/nm_settings_*_3_7.txt`). Here H runs over cyclic p-groups only, one generator per p-power cycle type, even permutations only when G = A_n. The fusion is by G-orbits of H-fixed sets: for A_n these are A_n-orbits, which are finer than isomorphism classes. Candidates with more than 16 coordinate orbits were skipped; these are all small-p groups, which the counting race predicts cannot force.

| n | chiral graphs (A_n on pairs) | directed (S_n on arcs) | directed chiral (A_n on arcs) | 3-uniform (S_n on triples) |
|---|---|---|---|---|
| 3 | **C₃ forces** | **C₃ forces** | nothing forces | (one coordinate) |
| 4 | nothing forces | nothing forces | nothing forces | **C₂, C₂+2, C₄ force** |
| 5 | nothing forces | nothing forces | nothing forces | **C₅ forces** |
| 6 | nothing forces | nothing forces ᵈ | nothing forces | nothing forces |
| 7 | **C₇ forces** | nothing forces ᵈ | nothing forces ᵈ | nothing forces ᵈ |

ᵈ Some candidates were skipped (more than 16 coordinate orbits): C₂ at n = 6 on arcs; at n = 7, C₂+2 and C₃ (A_n on arcs), C₂, C₂+2 and C₃ (S_n on arcs), and C₂, C₂+2 and C₂+2+2 (triples).

The entries agree with every known data point: the chiral counterexamples at n = 4 and 5, the directed chiral one at n = 3, the exhaustive "none" for directed n = 3, and RV on 3 or 4 coordinates. Three readings:
- **Chiral graphs at n = 7 are settled: no non-evasive chiral graph property has mismatched endpoints.** C₇ ≤ A₇. By Turner, circulants on ℤ₇ are isomorphic exactly via the multipliers a ∈ ℤ₇\*; the even ones, the squares {1, 2, 4}, are the ones in A₇. The A₇-fusion is therefore finer than iso, but it still forces, and the computation confirms this. At n = 5 the only even nontrivial multiplier is −1 (x ↦ 2x is a 4-cycle), so the fusion is too weak. That is consistent with the A₅ counterexamples.
- **Directed: nothing forces at prime n.** Circulant digraphs Cay(ℤ_p, S) have arbitrary S, so there are about 2^{p−1}/(p − 1) classes, against about 2^{(p−1)/2}/((p − 1)/2) for graphs. By the counting race, C_p loses already at p = 5.
- **3-uniform at n = 5 is the graph case** (complementation of triples gives pairs). At n = 6 and 7, nothing forces.

μ\*_nm in these settings uses the same proof. *Directed:* the a/2 step is lost, because an arc's orbit is at least |H : H_x| = a for every p, and for p = 2 the stabiliser H_x again fixes a second point (a − 1 is odd). So μ\*_{nm,dir}(n) is the largest prime-power divisor of n or n − 1, for any p including 2. This gives 3, 4, 5, 5, 7 at n = 3, …, 7, matching the computation. *Chiral:* **μ\*_{nm,chi}(n) = μ\*_nm(n) for every n ≥ 4.** The upper bound holds because A_n's p-groups are among S_n's. For odd p the cyclic groups of the lower bound are even. For p = 2 with block size 2^j ≥ 4 (the only case where p = 2 can win, since its value 2^{j−1} must be at least 2), replace each cyclic block by a regular action of the non-cyclic group C_{2^{j−1}} × C₂, acting diagonally on the blocks. A regular action of a non-cyclic 2-group is an even permutation group. Edge orbits within a block are a/2 for {x, hx} with h an involution and a otherwise; cross-block orbits are a. So the least orbit is again 2^{j−1}. *Directed chiral:* by the same replacement, μ\*_{nm} on arcs under A_n equals the directed value for n ≥ 4. The one exception is a block size of 2 with an odd number of blocks, but then n − f = 2m with m odd ≥ 3, and an odd prime divisor of m already exceeds 2.

**How sharp the ladder is where counterexamples exist.** The known counterexamples all have mismatched endpoints and are not monotone: the A₄ example at N = 6, Illies at 12, and the A₅ and 2⁴:5 ones at 10. The monotone weakly symmetric question has none, so this setting is the only place where the method's sense of where a counterexample can live is tested against real ones. The counting filter of §4 (`rv_counting_degree.py`) is, in this section's terms, M\*_{nm,CR+bal} plus balance on the two halves of the first query, applied group by group.
- **Group by group, it is exact at the minimal level at N = 6 and 10.** The minimal survivors are exactly the groups that carry counterexamples: A₄ at 6; A₅ and 2⁴:5 at 10 (`outputs/rv_minimal_survivors.txt`). It errs only at larger groups that survive the filter but carry nothing: S₄ and A₅ on 6 points, and 6 groups at degree 10 that needed exact search. There the extra symmetry kills every candidate deeper in the decision tree, which the congruences do not see.
- **At N = 12 it is weak.** It rules out 13 of the 301 transitive groups. This is consistent with counterexamples being widespread there (Illies's ℤ/12, compositions of the degree-6 one), but it does not single them out.
- **Function by function** (`rv_rung_census.py`, `outputs/rv_rung_census_6.txt`), counting f with f(∅) = 1 and f(X) = 0:

| G on the 6 edges of K₄ | all | CR | + balance | + first-query halves | non-evasive |
|---|---|---|---|---|---|
| A₄ | 1,024 | 256 | 56 | 12 | 4 |
| S₄ | 512 | 128 | 24 | 4 | 0 |

  The 4 for A₄ become §2.1's eight systems once both endpoint orders are counted. So the congruence rungs narrow the field by a factor of about 20, the first query by a further factor of about 5, and the true examples are a third of what remains. The last step, from 12 to 4 and from 4 to 0, is the part only exact search does: it is the deeper-query structure, the analogue of collapsibility beyond the first query. `rv_counting_level2.py` adds the conditions for the second to fourth queries; at degree 15 it rules out neither survivor.
- **Reading.** Where counterexamples exist, the ladder draws the boundary well at the level of which groups can host one, and loosely at the level of which functions. It gives no hint of a construction: the 12 survivors at A₄ include the 4 examples, with nothing distinguishing them short of the depth computation.

**Illies's group itself: the ladder is flat and tight** (`nm_z12.py`, `outputs/nm_z12.txt`). Let G = ℤ/12 act regularly. Its p-subgroups are C₂ = ⟨6⟩, C₄ = ⟨3⟩ and C₃ = ⟨4⟩, with point orbits of sizes 2, 4 and 3, so μ\*_nm = 4, from C₄. G is abelian, so the N, N\* and iso fusions all equal G-fusion. Each value below is the least e_max over G-invariant f with f(∅) = 1 satisfying that rung, computed with CP-SAT.

| rung | C₂ | C₄ | C₃ | all at once (CR) | + balance | + first-query halves | non-evasive |
|---|---|---|---|---|---|---|---|
| no fusion | 2 | 4 | 3 | | | | |
| G-fusion | 4 | 4 | 3 | 4 | 4 | 4 | **4** (Illies) |

Every rung from μ\*_nm up to the first query gives 4, whether or not mismatched endpoints are imposed. Illies's family is non-evasive with e_max = 4 (its largest members are the 3 full rows), so **M\*_{nm,NE}(ℤ/12) = 4** and the whole ladder is equal to it. Here the ladder does hint at the counterexample in one sense: it says a non-evasive ℤ/12-function needs a true set of size 4, which can be the orbit of the subgroup that gives μ\*_nm, and Illies's rows are exactly C₄'s orbits. What it does not say is which sets of size ≤ 4 to take: the bound is met, but the rungs leave that choice open.

**n = 6.** Fusion lifts the value from 5 to 6, and nothing in the table lifts it further. Settling n = 6 needs hereditary balance or more, which is what the searches of §4 and `orbital-evasiveness-notes.md` §7.14 attempt.

**Standing.** Definitions, chain and the balance-on-top argument: proved (one line each). Values: computed as stated; μ\*_nm: proved for all n (closed formula above). The prime-selection heuristic and "the single-group rungs force only at n = 5 and 7": checked through n = 13, not proved. The long paper may mention this ladder in a paragraph; the details stay here.

---

## 4. The open degrees, and what is in hand

**The counting filter** (`rv_counting_degree.g`, `rv_counting_degree.py`) imposes necessary conditions:
- balance on the cube and on both halves of the first query;
- the congruence above for every cyclic p-subgroup, on the cube and on the halves.

Its outputs are in `outputs/rv_counting_degree{6,10,12,14,15,21}.txt`. A counterexample under G is also one under every transitive subgroup, so only **minimal survivors** matter (`outputs/rv_minimal_survivors.txt`). Adding the conditions for the second to fourth queries (`rv_counting_level2.py`) rules out neither degree-15 survivor.

**Calibration.** The filter is necessary, not sufficient:
- at 6 it leaves A₄ and two groups with none;
- at 10 it leaves 8 groups, of which exactly 2 carry examples;
- at 12 it leaves 289 of 301 groups and says almost nothing.

**The pattern.** Every minimal survivor at 6, 10, 14, 15 and 21 is either almost simple, or of the form **p^k : q**, a p-group extended by a cyclic group of prime order (2²:3, 2⁴:5, 2³:7, 3⁴:5, 3⁶:7). Both kinds carry counterexamples at 6 and 10.

**The 2^{q−1}:q guess.** Does 2^{q−1}:q on 2q points carry a counterexample for every odd prime q? Yes at q = 3 and 5. At **q = 7** (T(14,21)):
- K = 8 split, 256 cubes (`outputs/split_grp_14_21.txt_k8.ledger`). By the sensitivity fact only cubes 128–191 are genuine candidates. 128–135 are INFEASIBLE; 136–163 each hit limits of 45–200 s.
- Fixing the transversal choice WLOG did not help at first. Its K = 8 split (`outputs/split_grp_14_21.txt_k8_fix1093-1.ledger`) had 136 of 256 cubes INFEASIBLE and 10 UNKNOWN at 60 s.
- **Result: a counterexample.** Resumed on the laptop at 600 s per cube with 6 jobs, the same split found one in cube 151 after 212 s (`outputs/split_grp_14_21.txt_k8_fix1093-1_cube151.out`, 152 class representatives; log `outputs/split14_21.log`). So **the guess holds at q = 7**.

**Degree 15.**
- **Result: a counterexample under 3⁴:5.** It was found by the anti-self-dual sub-split of cube 227, in sub-cube 113 of the 265720 = 0 branch (`outputs/split_grp_15_26.txt_k8_ends_selfdual_cube227_hard_k8_cube113.out`, 112 class representatives).
  - **Checked independently** (`verify_points_depth.py`, `depth_points.c`, which share no code with the search; output `outputs/rv15_26_counterexample_verify.txt`). The group file is closed under composition and transitive, of order 405. The closure of the representatives is G-invariant, with 16,384 = 2¹⁴ members. f(∅) = 1, f(X) = 0, and f(X ∖ A) = 1 − f(A) for every A. The exact decision-tree depth, by dynamic programming over all 3¹⁵ subcubes, is **D = 14**. Controls: OR gives 15, a dictator 1.
  - **Shape.** f is 112 of the 224 orbits of 3⁴:5 on subsets. It contains every set of size at most 2, 405 of the 455 3-sets, and no set of size 13 or more. It is not monotone: 44,100 pairs A ∈ f, A ∖ {x} ∉ f. It is almost, but not quite, a function of the block pattern in cycle order: 8 of the 208 rotation classes of patterns are split.
  - **Consequences.** Degree 15 is settled, and so is every multiple of 15 (§2.4). The monotone question at 15 (`monotone-transitive-note.md` §6 item 3a) is untouched, since f is not monotone.
- **The search history, 3⁴:5 (T(15,26)).**
  - A monolithic CP-SAT run stalled after 2 h 22 min (`outputs/ce15_26.log`).
  - The K = 10 split (`outputs/split_grp_15_26.txt_k10.ledger`) has 1,020 of 1,024 cubes INFEASIBLE. Only 707, 711, 739 and 743 remain, each over 250 s, all inside the 256 genuine cubes 512–767.
  - A 4-hour laptop run (4 parallel jobs) left all four still UNKNOWN.
  - They are now being sub-split, 64 sub-cubes each. In cube 707, 7 of the first 14 sub-cubes were INFEASIBLE within 120 s (`outputs/split_grp_15_26.txt_k10_cube707_k6.ledger`).
  - If 3⁴:5 has a counterexample, it is in one of these four.
  - **Inside the four cubes,** further splits (Passes A and B, `scripts/LONG_RUNS.md`) leave, in every cube, exactly the branch where two size-12 classes, 265720 and 620014, are 0: 120 sub-cubes per cube. All four cubes behave identically, but the normaliser of 3⁴:5 (order 9,720) does not relate them.
  - **What those classes are** (`describe_classes_15_26.py`). 3⁴:5 is the sum-zero part of C₃ ≀ C₅, acting on 5 blocks of 3 points. Its classes are described by block patterns in cycle order.
    - 265720 has pattern (3,3,2,2,2). Its complement (0,0,1,1,1) is in class 13, which every open cube fixes to 1.
    - 620014 has pattern (3,2,3,2,2). Its complement (0,1,0,1,1) is in class 31, also fixed to 1.
    - So the fast branches are where f agrees on a complementary pair, and **the hard core is where f is anti-self-dual on both pairs**: f(Ā) = 1 − f(A).
  - **Anti-self-dual f, searched directly** (`SELFDUAL=plain` with `nonevasive_split.py --k 8 --ends`). This is the shape of the 18 anti-self-dual chiral examples at n = 5. **254 of the 256 cubes are INFEASIBLE**, most in about 12 s. Cubes 199 and 227 time out at 240 s; their sub-splits stand at 7 INFEASIBLE and 6 UNKNOWN, and 9 and 4 (ledgers `outputs/split_grp_15_26.txt_k8_ends_selfdual*.ledger`). An anti-self-dual counterexample under 3⁴:5 is therefore confined to two cubes.
    - **Laptop run (6 jobs, 150 s per sub-cube).** In both cubes the odd k6 sub-cubes are those with 265720 = 1. Fixing 265720 = 0 and splitting on 8 more classes: cube 199 has 226 of 256 INFEASIBLE and 30 UNKNOWN; cube 227 found the counterexample in sub-cube 113 after 157 s, which stopped the run (ledgers `…_cube199_hard_k8.ledger`, `…_cube227_hard_k8.ledger`, log `outputs/split15_selfdual_hard.log`).
- **A₅ (T(15,5)): partly searched, parked.** Anti-self-dual split (`SELFDUAL=plain`, `--ends`, K = 8; 688 complete classes; `outputs/split_grp_15_5.txt_k8_ends_selfdual.ledger`, log `outputs/split15_5.log`): **242 of 256 cubes INFEASIBLE, 14 UNKNOWN.**
  - *Timing is bimodal, with a high threshold.* Settled cubes took 28–40 s. The 14 open ones (39, 54, 75, 90, 99, 114, 141, 156, 165, 180, 201, 216, 225, 240) survived 60 s and then 600 s.
  - *Prediction held.* The root-refutation probe said cube 54 needs search (`session-log-20.md` §159).
  - *A curiosity, unchecked.* Twelve of the 14 come in pairs with indices summing to 255, which suggests the anti-self-duality pairs cubes.
  - *Scope.* So there is no anti-self-dual counterexample under A₅ outside those 14 cubes. Inside them it is open, and nothing is known without the anti-self-duality restriction.
- **The nilpotent-number guess is refuted.** 15 is a nilpotent number (every group of order 15 is cyclic), and it still carries a counterexample. The guess was that 15 would be the first composite degree, not a multiple of 6 or 10, with none.

**Degree 14.**
- **Result: a counterexample under 2⁶:7** (`outputs/split_grp_14_21.txt_k8_fix1093-1_cube151.out`).
  - **Checked independently** (`verify_points_depth.py`, `depth_points.c`; output `outputs/rv14_21_counterexample_verify.txt`). The group file is closed and transitive, of order 448. The closure of the representatives is G-invariant, with 8,416 members. f(∅) = 1 and f(X) = 0. f is not anti-self-dual. Exact depth: **D = 13**. Controls: OR gives 14, a dictator 1.
  - **Also under 2³:7 = T(14,6).** Its group file is a subset of T(14,21)'s, and the checker, given all 8,416 members explicitly, confirms invariance, transitivity (order 56) and D = 13. (Closing the 152 representatives under the smaller group gives a different, smaller function, which is evasive; the representatives are T(14,21)-classes.) So the minimal survivor 2³:7 carries a counterexample.
  - **Shape.** Members by size, 0 to 12: 1, 14, 35, 112, 413, 952, 1,715, 2,178, 1,589, 714, 392, 238, 63. It has none of size 13 or 14, and it is far from monotone: 24,626 pairs A ∈ f, A ∖ {x} ∉ f.
  - **Consequences.** Degree 14 is settled, and with it every degree up to 19. Every multiple of 14 follows (§2.4). The monotone question at 14 (`small-numbers.md`) is untouched.
- **The other minimal survivors** (for the group-by-group picture only; neither contains 2³:7: 56 does not divide 1,092, and PSL(3,2) has no subgroup of order 56, its maximal subgroups being S₄ and 7:3):
  - **PSL(2,13) = T(14,30): no counterexample.** The K = 8 split (52 complete classes) has all 256 cubes INFEASIBLE, each in about 1 s, 91 s in all on the laptop (`outputs/split_grp_14_30.txt_k8.ledger`, log `outputs/split14_30.log`).
  - **PSL(3,2) = T(14,10): partly searched.** The K = 8 split (156 complete classes; `outputs/split_grp_14_10.txt_k8.ledger`, log `outputs/split14_10.log`) has 244 of 256 cubes INFEASIBLE. The other 12 are UNKNOWN at 1,800 s on the laptop. They share singleton = 1, co-singleton = 0, class 4 = 1 and class 265720 = 0, and form two regions: 2188 = 1 (cubes 176–183), and 2188 = 0 with 13 = 1 (cubes 162, 163, 166, 167). **Parked open.** Further splitting did not converge:
    - **Region B** (`outputs/split_grp_14_10.txt_k8_hardB.ledger`, all 256 sub-cubes, final pass at 30 s): 208 INFEASIBLE. The 48 UNKNOWN form exactly two pieces, both with 2191 = 0: **C1** (264991 = 0, 796432 = 0; 32 sub-cubes) and **C2** (264991 = 1, 796432 = 1, 88573 = 0; 16 sub-cubes). An earlier description, "2191 = 0 and 264991 = 0", fitted only the first 91 sub-cubes, all of which had 796432 = 0.
    - **C1 sub-split** (`outputs/split_grp_14_10.txt_k8_hardB_C1.ledger`, 600 s; stopped after 76 of 256 in about 100 minutes): 16 INFEASIBLE, each in about 5 s, and 60 UNKNOWN, each at the full 600 s. In this sample the INFEASIBLE ones are exactly those with 85 = 0, 88573 = 1 and 265639 = 1. That is a description of 76 sub-cubes, not a rule.
    - **The shape of the failure.** The behaviour is bimodal (5 s or beyond 600 s), and the open fraction grows with depth: 12 of 256, then 48 of 256, then 60 of 76. So the hardness is spread across the remaining classes rather than localised. C2 and region A were not run.
    - **What it would take.** A different method rather than more splitting, for example the complete χ conditions for PSL(3,2)'s subgroups, or a search organised around its 7:3 subgroup. Degree 14 itself is settled, so this matters only for the group-by-group picture.

**Degree 21.** Not searched.

---

## 5. Tools

| script | what it does |
|---|---|
| `nonevasive_search.py N --group FILE [--parity]` | exact CP-SAT search for any permutation group given as an element list (`outputs/groups/grp_N_I.txt`, written by `group_elements.g`). Options: FIX, TIE, SENS, SELFDUAL, COUNT and OUTALL; progress on stderr. |
| `nonevasive_split.py` | cube-and-conquer over 2^K sub-problems, with a resumable ledger in outputs/ |
| `nonevasive_dfs.c` (+ `nonevasive_dfs_export.py --points`) | exhaustive depth-first search; `--ckpt` makes it resumable |
| `depth_verify.py FILE N points GROUPFILE` | independent check: the exact decision-tree depth by DP over all 3^N subcubes |
| `verify_points_depth.py OUT N GROUPFILE`, `depth_points.c` | the same check in C, fast enough for N = 15 (about 10 s): group closure and transitivity, invariance, endpoints, anti-self-duality, exact depth, with OR and dictator controls |
| `rv_counting_degree.py`, `rv_counting_level2.py` | the counting filters |
| `rv_wreath_ties.py` | structured ansatzes for 2^{q−1}:q |
| `nm_ladder.py`, `nm_exhaustive.py`, `nm_values.py`, `nm_skipped8.py`, `nm_mu_formula.py`, `nm_settings.py`, `rv_rung_census.py`, `nm_z12.py`, `nm_minmax8.py`, `nm_iso_small.py`, `nm_fusion_levels.py`, `nm_iso_by_p.py`, `nm_mp.py`, `nm_level2p.py`, `nm_level3p_bound.py`, `nm_fixedpts.py`, `nm_fixedpts_scan.py`, `nm_fixedpts_r.py`, `nm_blockrule.py`, `nm_blockrule_general.py`, `nm_crbal.py`, `nm_mp_dir.py` | the nm ladder of §3a: per-group verdicts and values at each fusion level, the exhaustive subgroup check, and the min–max values |
