# Rivest–Vuillemin's question: mismatched endpoints without monotonicity

*Consolidated from `monotone-transitive-note.md` §5b, `chiral-graph-properties.md` §6 and `orbital-evasiveness-notes.md` §7.14. Those sections keep their worked details, Illies's 3 × 4 grid among them; this note keeps the current picture. Scripts and outputs are cited inline. `LONG_RUNS.md` (in `scripts/`) lists the runs that would settle the open cases.*

**The question.** Let a transitive group G act on N points, and let f be a G-invariant Boolean function on the subsets. Rivest and Vuillemin (1976) conjectured that **f(∅) ≠ f(X) forces f to be evasive**, i.e. to have decision-tree depth N. Their abstract calls this a "general conjecture" for which they "present evidence", and proves it at prime powers N by Sylow counting. Monotonicity is not assumed; with it, the question becomes the weakly symmetric ARK question of `monotone-transitive-note.md`.

The prime-power proof is the class-equation argument: orbits off the fixed set of a p-group come in multiples of p. Its generalisation fails much as "every finite group is nilpotent" fails. The question here is *which* composite degrees carry counterexamples, and why.

---

## 1. Status by degree

The settled degrees are all those up to 14 except 14 itself, plus 16, 17, 18 and 19.

| N | status | groups carrying a counterexample | source |
|---|---|---|---|
| prime powers | no counterexample (RV) | — | Rivest–Vuillemin |
| **6** | **counterexample**, the smallest | exactly one: A₄ = 2²:3 on the 6 edges of K₄ (eight functions, D = 5) | §2.1; `rv_search.c`, `rv6_a4.py` |
| **10** | **counterexample**; **complete** | exactly two: A₅ on the 10 pairs of [5], and 2⁴:5. The other 43 transitive groups admit none: 37 by counting, 6 by exact search. | §2.2, §2.3; `outputs/rv_degree10_exact.txt` |
| **12** | counterexample | Illies (ℤ/12 on a 3 × 4 grid, full group S₃ × D₄); also the composition of the N = 6 example | `monotone-transitive-note.md` §5b |
| **14** | **open** | counting leaves 13 of 63 groups. Minimal survivors: 2³:7, PSL(3,2), PSL(2,13). Lovász–Young assert a counterexample, never constructed. | §4 |
| **15** | **open: two groups left** | counting leaves 18 of 104; the minimal survivors are A₅ and 3⁴:5. 3⁴:5 is 1,020 of 1,024 cubes searched, with no counterexample. | §4 |
| 18 | counterexample (multiple of 6) | — | §2.4 |
| **21** | open | counting leaves 19 of 164; minimal survivors 3⁶:7 and PSL(3,4). Not searched. | §4 |
| multiples of 6 or 10 | counterexample | composition | §2.4 |

**Graph-shaped versions** (G = S_n or A_n on pairs, or on arcs):
- **Ordinary graph properties:** none on n ≤ 5 vertices (n = 4 exhaustively; n = 5 by Adamaszek, whose unique non-evasive property has matched endpoints). n = 7: none, by counting. **n = 6 and n = 11 are open**; n = 6 resisted about 5 hours of search (`orbital-evasiveness-notes.md` §7.14).
- **Chiral graph properties (A_n):** counterexamples at **n = 4** (the A₄ one above) and **n = 5** (254 of them, §2.2). n = 6 is open.
- **Digraphs (S_n on arcs):** none at n = 3. n = 4 is open: the direct search was undecided after about 4 minutes, and a split leaves a hard core of cubes.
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

If f is a counterexample on k points under G, then f(AND(B₁), …, AND(B_k)) on blocks of size m is a counterexample on km points under G ≀ S_m, with D ≤ D(f)·m. Applying a mismatched outer function to copies of f also works. Hence every multiple of 6 and of 10 carries one. At 12 both compositions were checked: D = 10.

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

**Two cheap necessary facts:**
- **Balance.** Every subcube a non-evasive tree reaches has signed count 0.
- **Sensitivity.** D ≥ s(f), so no point is sensitive to every coordinate. Under a transitive group, this forces f(singleton) = f(∅) and f(co-singleton) = f(X).

---

## 3a. The nm ladder: the μ\*-type quantities without monotonicity

`orbital-evasiveness-notes.md` §7.14 has the basic facts: a non-evasive f is balanced, and for a p-subgroup H, Σ over H-invariant inputs of (−1)^{|x|} f(x) ≡ 0 (mod p). This section organises those facts into a ladder with the same shape as the monotone one (`threshold-beyond-mu.md` §1), and records its values for graph properties at small n. Scripts: `nm_ladder.py`, `nm_exhaustive.py`, `nm_values.py`, `nm_skipped8.py`; outputs `outputs/nm_*.txt`.

**Normalisation.** f is G-invariant with **f(∅) = 1**, replacing f by 1 − f if needed; this preserves non-evasiveness. The normalisation matters for reading existence statements. The scorpion property excludes ∅, so the f to study is "not a scorpion". Read without the flip, scorpions look like a counterexample to "some nonempty H-fixed graph is true"; with it, every circulant is true, since a regular graph is never a scorpion, and the statement holds as fully as it can. For odd p the congruences themselves do not depend on the normalisation: every H-orbit on the coordinates has odd size, so the all-ones assignment contributes Π(1 + (−1)^{|O|}) = 0, and f and 1 − f satisfy the same congruence up to sign. For p = 2 they can differ.

**No endpoint hypothesis.** Every rung below is a statement about every non-evasive f, whatever f(K_n) is. With mismatched endpoints a rung strong enough gives a contradiction. With matched endpoints it gives structure: which H-fixed graphs can be true together.

**The rungs.** For a p-subgroup H ≤ G (p ranging over all primes) and a fusion level X:
- **μ\*_nm(n)** = max over H of H's least orbit on the coordinates. A non-evasive f has a true nonempty H-fixed set, so a true set of size ≥ μ\*_nm. Like μ\*, this rung is monotone in f, so its max–min and min–max agree.
- **μ\*_{nm,X}(n)** = max over H of m_X(H), the least e_max of an f that satisfies H's congruence and is constant on the X-classes of H-fixed sets. The levels are: no fusion; **N**, the orbits of N_G(H); **N\***, the stabiliser of H's orbit partition; **iso**, the G-orbits (for graphs, isomorphism classes). Each is legitimate because f is G-invariant. iso is everything one H can see.
- **M\*_{nm,OCR}(n)**: one f passes every H's congruence at once (min–max). **M\*_{nm,OCR+bal}**: with exact global balance as well.
- **M\*_{nm,NE}(n)** = min e_max over non-evasive f. **Rivest–Vuillemin at (n, G) is M\*_{nm,NE} = N**, the analogue of "ARK at n is M\*_NE = C(n,2)".

The chain is μ\*_nm ≤ μ\*_{nm,none} ≤ μ\*_{nm,N} ≤ μ\*_{nm,N\*} ≤ μ\*_{nm,iso} ≤ M\*_{nm,OCR} ≤ M\*_{nm,OCR+bal} ≤ M\*_{nm,hered} ≤ M\*_{nm,NE}. Here M\*_{nm,hered} is hereditary balance (balance on the subcubes of a query-tree prefix), the analogue of collapsibility.

**How it differs from the monotone ladder.**
- *Exact balance sits on top of every p-group rung.* Sets not fixed by H fall into orbits of size a positive power of p, so Σ over Fix(H) ≡ σ(f) (mod p), and σ(f) = 0 implies every congruence. In the monotone ladder the trivial group's rung G\* is incomparable with the Oliver rungs, because trivial-top Oliver groups give *exact* χ = 1 through the cyclic layer. Here there is no cyclic layer, so the nm rungs form a chain.
- *χ = iso.* Going from iso to χ in the monotone ladder adds the embedding relations through down-closure. Without monotonicity there is nothing to add.
- *At prime n, N = N\* = iso for H = C_n.* Turner (J. Combin. Theory 3 (1967) 136–145): two circulants Cay(ℤ_p, S), Cay(ℤ_p, S′) are isomorphic iff S′ = aS for a unit a, i.e. via the normaliser AGL(1, p).
- *The collapse target is matched endpoints, not triviality.* In the good cases the rungs force f(∅) = f(K_n). That class is rich: scorpions, Adamaszek's property at n = 5. So there is no full collapse. The rungs are necessary conditions, and "matched endpoints" does not imply non-evasive. The informative question is the weakest rung from which matched endpoints follow. On the mismatched slice every rung is empty in the good cases, which is the equality-all-the-way analogue of "nontrivial ∧ non-evasive = ∅".

**Which primes help: a counting race.** Leave out ∅ and K_n; a fusion level gives k middle classes with residues cᵢ (mod p). Mismatched endpoints survive iff some subset of the cᵢ sums to −1 (mod p). k residues typically cover ℤ/p once 2^k exceeds p, so forcing needs k at most about log₂ p. Small primes are hopeless: at p = 2, one class with an odd signed count already defeats the rung. What helps is a large p whose p-groups have few orbits on the coordinates: for graphs, p = n. For C_p at prime n the middle classes number about 2^{(p−1)/2}/((p−1)/2) — 1 at p = 5, 2 at p = 7, 6 at p = 11 (2⁶ > 11), 12 at p = 13 — so the single-group rungs force only at n = 5 and 7. There is no analogue of the bounded-cofactor number theory: without a cyclic layer, no group mixes primes, so only one prime's orbit structure counts at a time. The heuristic is checked through n = 13 below. It is not proved for all n.

**Values for graph properties.** H runs over every nontrivial subgroup of a Sylow p-subgroup of S_n, for every p; every p-subgroup is conjugate to one of these. The exception is n ≥ 9, where only the cyclic groups of p-power cycle type and the Sylow subgroups of Young subgroups were run ("candidates").

| n | N | μ\*_nm | none | N | N\* | iso | OCR | OCR + bal | NE |
|---|---|---|---|---|---|---|---|---|---|
| 4 | 6 | 3 | 3 | 3 | 3 | 3 | 3 | 3 | 6 ᵃ |
| 5 | 10 | 5 | 5 | **10** | **10** | **10** | 10 | 10 | 10 |
| 6 | 15 | 5 | 5 | 6 | 6 | 6 | 6 | 6 | open |
| 7 | 21 | 7 | 7 | **21** | **21** | **21** | 21 | 21 | 21 |
| 8 | 28 | 7 | 7 | 7 ᵇ | 7 ᵇ | 7 | — | — | not known |
| 9 | 36 | ≥ 9 ᶜ | — | — | — | < 36 ᶜ | — | — | not known |
| 10 | 45 | ≥ 9 ᶜ | — | — | — | < 45 ᶜ | — | — | not known |
| 11 | 55 | ≥ 11 ᶜ | — | — | — | < 55 ᶜ | — | — | open |
| 12 | 66 | ≥ 11 ᶜ | — | — | — | < 66 ᶜ | — | — | not known |
| 13 | 78 | ≥ 13 ᶜ | — | — | — | < 78 ᶜ | — | — | not known |

ᵃ Every graph property at n = 4 is evasive (`orbital-evasiveness-notes.md` §7.14), so NE = 6, while the rungs stop at 3: a gap between M\*_{nm,OCR} and M\*_{nm,NE}, like the monotone M\*_OCR(6) = 9.
ᵇ Not computed directly; sandwiched between the no-fusion and iso values. At n = 8 the 20 subgroups with more than 16 orbits on pairs were run separately (`nm_skipped8.py`); each has value ≤ 4.
ᶜ Candidate groups only. "< N" means no candidate forces matched endpoints at the iso level; the values themselves were not computed.

**Exhaustive check of the single-group verdict** (`nm_exhaustive.py`, iso level, which covers N and N\*): at n = 4, 6 and 8 no p-subgroup forces matched endpoints; at n = 5 and 7 exactly one subgroup class does, C_n. At n = 4 and 6, all congruences together with exact balance still admit a mismatched solution. **μ\*_nm among the candidates** is the largest prime power q ≤ n with n − q ≤ 1, realised by C_q. One fixed point only adds cross orbits of size q, but two fixed points give an orbit of size 1.

**n = 6.** Fusion lifts the value from 5 to 6, and nothing in the table lifts it further. Settling n = 6 needs hereditary balance or more, which is what the searches of §4 and `orbital-evasiveness-notes.md` §7.14 attempt.

**Standing.** Definitions, chain and the balance-on-top argument: proved (one line each). Values: computed as stated. The prime-selection heuristic and "the single-group rungs force only at n = 5 and 7": checked through n = 13, not proved. The long paper may mention this ladder in a paragraph; the details stay here.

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
- Fixing the transversal choice WLOG did not help.

**Degree 15.**
- **3⁴:5 (T(15,26)).**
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
- **A₅ (T(15,5)):** about 240,000 orbits; not attempted.
- If both are INFEASIBLE, **15 is the first composite degree that is not a multiple of 6 or 10 with no counterexample**. 15 is a nilpotent number: every group of order 15 is cyclic.

**Degree 14.** No exact search beyond the q = 7 split.

**Degree 21.** Not searched.

---

## 5. Tools

| script | what it does |
|---|---|
| `nonevasive_search.py N --group FILE [--parity]` | exact CP-SAT search for any permutation group given as an element list (`outputs/groups/grp_N_I.txt`, written by `group_elements.g`). Options: FIX, TIE, SENS, SELFDUAL, COUNT and OUTALL; progress on stderr. |
| `nonevasive_split.py` | cube-and-conquer over 2^K sub-problems, with a resumable ledger in outputs/ |
| `nonevasive_dfs.c` (+ `nonevasive_dfs_export.py --points`) | exhaustive depth-first search; `--ckpt` makes it resumable |
| `depth_verify.py FILE N points GROUPFILE` | independent check: the exact decision-tree depth by DP over all 3^N subcubes |
| `rv_counting_degree.py`, `rv_counting_level2.py` | the counting filters |
| `rv_wreath_ties.py` | structured ansatzes for 2^{q−1}:q |
| `nm_ladder.py`, `nm_exhaustive.py`, `nm_values.py`, `nm_skipped8.py` | the nm ladder of §3a: per-group verdicts and values at each fusion level, the exhaustive subgroup check, and the min–max values |
