# The rung dictionary across variants: monotone, non-monotone, ternary, and higher arity

*Companion to `orbital-evasiveness-notes.md` (the monotone ladder, §7.2 and its implication chart), `rv-mismatched-endpoints.md` §3a (the non-monotone rungs and the μ\*_nm formula), and `directed-graph-properties.md` (the oriented model). This note compares how the μ\* ladder translates between three worlds, and sketches a fourth, higher arity, that has not been explored computationally.*

**Reading guide.** §1 is the comparison. §2 says why the ladder branches in one world and is a chain in the other two. §3 collects what is known in the ternary (oriented) world. §4 is the higher-arity picture, theory only. §5 lists what is open.

---

## 1. Three worlds

| | monotone Boolean | non-monotone Boolean | monotone ternary (oriented graphs) |
|---|---|---|---|
| object | down-set of the Boolean cube, i.e. a simplicial complex Δ_P | arbitrary Boolean function | down-set of a product of three-element posets V = {0 < 1, 0 < 2} |
| nontriviality | f(∅) ≠ f(top) | f(∅) = 1 normalised | strict: ∅ ∈ P, no tournament in P |
| what non-evasiveness gives | collapsible, so contractible, so χ̃ = 0 | the top Fourier coefficient vanishes | W(P) = 0, with weights (−2, 1, 1) |
| what a fixed set carries | a condition of its own | only residues of the global count | only residues of the global count |
| shape of the ladder | branching | a chain | a chain |
| usable primes | all, with the Oliver p → cyclic → q chain | all p-groups, including 2 | odd p only |
| what survives into the fixed set | monotonicity and topology | nothing | monotonicity and strict nontriviality |

**The rungs mean the same thing in every world.**
- **Plain:** some fixed structure must exist.
- **Congruence (the nontrivial-top level):** a count must vanish mod p.
- **Global:** the count must vanish exactly.
- **Degree:** the top coefficient must vanish.
- **Truth:** decision-tree depth.

What changes between worlds is which tools realise each rung and which rungs are independent of each other.

## 2. Why one world branches and the other two are chains

**Monotone Boolean.** Contractibility passes to p-group fixed sets (Smith), and Lefschetz applies to every cyclic group. So the fixed complex Δ_P^G satisfies a χ condition of its own, independent of χ(Δ_P). The trivial group's condition is global χ; the chart in `orbital-evasiveness-notes.md` §7.2 has Oliver-χ ⇒ global-χ for that reason. Global χ and the nontrivial-top rung are independent, with counterexamples both ways (228 and 24). The nontrivial-top, OCR and cyclic rungs separate, and the max–min over groups is a genuine optimisation.

**Non-monotone Boolean and ternary.** There is no topology; non-evasiveness gives only one integer identity. For any p-group Γ and any p-subgroup C of Γ,

> W(P^Γ) ≡ W(P^C) ≡ W(P) (mod p),

because Γ/C acts on P^C with p-power orbits and W is orbit-constant. So a fixed set carries nothing but residues of the global count. Two collapses follow from this one fact:

1. **Global equals unconditional Oliver-χ.** Applied to the trivial group, the global condition contains everything the nontrivial groups can say. In the monotone chart the arrow Oliver-χ ⇒ global-χ is strict; here it is an equivalence, and global ⇒ nontrivial-top follows.
2. **The nontrivial rungs merge.** Nontrivial-top, OCR and cyclic all become one condition per prime, W(P) ≡ 0 (mod p). Which p-group is used only changes how cheaply the residue is computed; the Sylow subgroup gives the smallest fixed set. Non-prime-power cyclic groups give nothing, since Lefschetz is gone.

This is the non-monotone log's observation ("exact balance implies every p-congruence, so unlike the monotone ladder the rungs form a chain", `session-log-20.md` §76), and the ternary world inherits it. **The ternary world is the non-monotone world with monotonicity added back and p = 2 taken away.**

**One further rung may sit in between.** Through the Burnside congruences, a cyclic group Z_{p²} gives W(P) ≡ W(P^{Z_p}) (mod p²). This is the analogue of the group-order global-χ rung. It first differs from the mod-p rung at n = 9.

## 3. The ternary world: what is known

*Scripts: `oriented_sweep.py`, `oriented_circulant_modp.py`, `oriented_sylow_modp.py`, `oriented_mu_plain.py`, `oriented_capped.py`, `oriented_revpair.py`. `session-log-20.md` §168.*

**The model.** An oriented graph on n vertices assigns to each of the C(n, 2) pairs one of three states: absent, or an arc in one of two directions. A query returns a pair's state. P is monotone decreasing (closed under arc deletion), S_n-invariant, and strictly nontrivial: ∅ ∈ P and no tournament in P. The conjecture is that every such P requires all C(n, 2) queries. By the lift (`directed-graph-properties.md` Proposition D4) it implies ARK: it is logically stronger, so harder to prove, and for the same reason it could be false with no consequence for ARK.

**The certificate.** W(P) = Σ_{D∈P} (−2)^{(number of absent pairs of D)}. At a leaf of a non-evasive tree some pair is still free, and its three weights sum to zero, so non-evasive implies W(P) = 0. Topologically, P is a subcomplex of the cross-polytope boundary (the join of C(n, 2) copies of S⁰). A leaf on which P is true everywhere is a sub-join, which is a **sphere**, not a cone. That is why collapsibility, and with it the Oliver argument, does not transfer. Ben-David's 2012 report claims collapsibility in exactly this setting; the claim fails (`literature-findings.md` §34). W itself is Rivest–Vuillemin's weight-enumerator argument: each free pair contributes a factor (1 + 2t), and W is the enumerator at t = −1/2.

**Results.**

| n | status | how |
|---|---|---|
| 3 | conjecture holds | exhaustive; also the congruence with Z₃ |
| 4 | conjecture holds | exhaustive: 37,378 strictly nontrivial properties, all evasive |
| 5 | conjecture holds | congruence mod 5 with Z₅ and its normaliser: 2 admissible fixed sets, neither with W ≡ 0 |
| 7 | conjecture holds | congruence mod 7: 5 admissible fixed sets, none with W ≡ 0 |
| 6 | open | each odd prime alone fails (mod 3: 5 of 12 fixed sets give W ≡ 0; mod 5: 5 of 22); the joint test has not been run |
| 8 | open | mod 7 with Z₇ fixing a point fails (24 of 205 fixed sets give W ≡ 0); mod 3 and mod 5 not completed |
| 9 | open | mod 3 with the Sylow subgroup Z₃ ≀ Z₃ fails (2 of 4 fixed sets) |
| 11, 13 | open | the mod-p test with Z_p fails (37 of 990 and 417,263 of 3,961,956); the joint test with other primes has not been run |

The failing fixed sets at n = 6, 8 and 9 stay failing when the fixed sets are also required to be closed under subgraph embedding (`EMBED=1`), so they are not artefacts of the over-approximation.

The n = 5 case can be checked by hand. The multipliers merge the four circulant tournaments into one orbit and the four one-class circulants into another, so the only admissible fixed sets are {∅} (W = 4) and ∅ with the one-class circulants (W = 4 − 8 ≡ 1 mod 5). No prior source for these results was found (`literature-findings.md` §34).

**The ladder at n = 4.** Of the 37,378 strictly nontrivial properties, all evasive, these many pass each rung:

| rung | passing |
|---|---|
| plain (a nonempty Z₃-fixed member) | 36,463 |
| congruence (W ≡ 0 mod 3) | 6,036 |
| global (W = 0) | 302 |
| top degree (all 64 degree-6 coefficients zero) | 60 |
| non-evasive | 0 |

The 60 at the bottom are evasive with no algebraic witness: depth exceeds degree. n = 4 is a power of 2, where the congruence gives nothing, so its evasiveness currently rests only on the exhaustive computation.

**The plain rung has a closed formula.**

> **μ\*_or(n) = the largest odd prime power dividing n or n − 1.**

- An odd-order group has no self-paired orbitals, so every arc orbit is an oriented graph and a nonempty invariant member contains one.
- The Sylow subgroup maximises the least pair orbit, since orbits only merge as the group grows.
- What is left is the odd-p half of the μ\*_nm formula (`rv-mismatched-endpoints.md` §3a), whose argument applies verbatim. It was checked for 3 ≤ n ≤ 20.

**The capped rungs do not follow μ\*_or, unlike the non-monotone ones.** In the non-monotone world, every rung through the congruence is met at μ\*_nm, by ∅ together with one least orbit. In the ternary world:
- At n = 4, plain, congruence and global are all first met at 3 arcs, which is μ\*_or(4).
- At n = 5 and 7 the congruence is **never** met at any cap; that is the theorem above.
- The natural construction fails. The down-closure of a least orbit O (or of O with its reverse, which is isomorphic to it) gives W(P) ≢ 0 mod n at n = 5 and 7. The normaliser merges one-class fixed configurations into orbits whose size keeps the reduced sum away from 0.

The difference is monotonicity and strict nontriviality surviving into the fixed set. They restrict the admissible fixed sets enough that the congruence can fail outright, which the non-monotone world never allows.

## 4. Higher arity (theory only, not explored computationally)

**The setting.** Let each coordinate take values in a finite poset with a unique bottom 0. The function is monotone on the product, and a group acts on the coordinates, and possibly on the states, compatibly with the order. Nontriviality is stated strictly: f(0) differs from f at every maximal element.

**The certificate generalises.** Choose a weight vector on each coordinate's states that sums to zero and is invariant under the state action. Then non-evasive implies W = 0, for the same reason as before: every leaf has a free coordinate. The mod-p step works whenever the weights are nonzero mod p, since W is orbit-constant.

**The k-state star, which generalises oriented graphs.** Each coordinate has a bottom and k − 1 incomparable maximal states; oriented graphs are k = 3. If the state action is transitive on the maximal states, the weight is forced to be (−(k − 1), 1, …, 1), and a fixed configuration's weight reduces to (−(k − 1))^{p^j} ≡ −(k − 1) (mod p). So:

> **The dead primes are exactly the primes dividing k − 1.**

- k = 2 (Boolean): none.
- k = 3 (oriented): 2.
- k = 4: 3 dies, and 2 is usable again.
- k = 7: 2 and 3.

So the loss of p = 2 for oriented graphs comes from k − 1 = 2, not from the higher arity as such. The theory weakens with arity, but it does not break, and it never loses all primes up to the arity.

**Caveats.**
- **Less state symmetry means more freedom.** If the group does not act transitively on the maximal states, the weights need only be constant on state orbits. There may then be several independent zero-sum choices, some avoiding the dead primes. The oriented case is rigid only because S_n reverses arcs.
- **The plain rung needs its own check.** It depends on which configurations a p-group can fix; for oriented graphs this came from the absence of self-paired orbitals in odd-order groups.
- **Other coordinate posets differ.** A chain 0 < 1 < 2 (edge multiplicities up to 2) has no state symmetry and a unique top again, so it is closer to the Boolean case, and some topology may return through a unary encoding. Not examined.

**A fair general statement.** The counting rungs (plain, congruence, global, degree) transfer to any weakly symmetric monotone function on a product of posets with a unique bottom, with the usable primes set by the arithmetic of the invariant weights. The topological layer, and the branching ladder it produces, is special to the Boolean monotone case.

## 5. Open

1. **Joint congruences.** At n = 6, 8, 9, 11 and 13, a single property must pass the congruence for every odd prime p ≤ n at once. Each prime alone fails, but no joint test has been run. This needs enumeration over properties, or a CSP over fixed-set data for several primes at once, rather than fixed sets one prime at a time.
2. **The mod-p² rung at n = 9,** and whether it is ever stronger than mod p in practice.
3. **Which primes close the congruence.** It closes at p = 3, 5 and 7 with Z_p and fails from 11 on. Is there a structural reason, for instance in how many one-class orbits the multipliers leave?
4. **~~Literature.~~ Checked (`literature-findings.md` §34):** W is Rivest–Vuillemin transplanted. The n = 5 and 7 results, the μ\*_or formula and the ladder were not found. Ben-David's 2012 collapsibility claim for this setting is false.
5. **The 60 properties at n = 4** that are evasive with no algebraic witness: what they have in common, and whether a finer invariant catches them.
