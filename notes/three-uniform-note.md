# The 3-uniform case: what transfers, what inverts, and what k = 2 was relying on

*This is row 3 of the hypothesis table in `orbital-evasiveness-notes.md` §1: the arity axis, which removes the full-density block, as against the group axis of `solvable-relaxation.md`, which removes the shifted-prime condition.*

> **What this note imports from k = 2, and one hazard in it.** The rung mechanism transfers arity-agnostically: z^F is the full twist — a statement about the group, not the pairing — so a cyclic-layer fusion costs nothing on the matching side at either arity, and the residual cost is Lemma C's twist–foreign coupling. **Gotcha: do not import a coprimality budget on F_mid.** There is none, at either arity. Unaffected by any of this: the orb₃ law and κ₃ arithmetic (§2), the Kantor classification and everything downstream (§3), the Galois machinery and its global-q coupling (§§2.2, 4.3), Lemma B′ and the supply analysis (§4.4, §5.5), the allocation formula and balance-point identity (§5.2, §5.7's κ_c = 2 identity), and §5.8.

*Companion to `enumeration-proof.md` and `arithmetic-of-density.md`. Works the Oliver-group machinery at k = 3 — properties of 3-uniform hypergraphs on n vertices — both for its own sake and as a fresh-eyes pass over the k = 2 programme in a setting where the answers are not already known. Nothing here is load-bearing for k = 2; where it contradicts a k = 2 document, the k = 2 document is right about k = 2 and this one is describing a different problem.*

**Status, section by section, since it varies sharply.**

| section | standing |
|---|---|
| §1 what transfers | a reading of the k = 2 proofs |
| §2.1 the orbit law | **proved**, and checked in Lean at every k (`KUniform.orbit_law`); verified exhaustively over 32 (c, d) pairs |
| §2.2.1 the 3 \| c failure | measured, with the mechanism identified |
| §2.2.2 the semilinear criterion | **proved**, necessity included; two clauses out of computational reach. The Oliver-constrained corollary rests on a layer split, whose branches are enumerated |
| §2.2.3 the c = 2^p family | **proved** for every prime p ≥ 5, with no Mersenne condition; freeness checked in Lean (`Mersenne.free`); verified at c = 32, 128 |
| §3.1 full density at k = 3 | **classified** — Kantor 1972; the list is c ∈ {5, 8, 32} and is complete. *The consequence the framework uses is independently swept in `khomog_verify.py`: every prime power in [6, 63] tested, only 8 and 32 are 3-homogeneous, and the order bound closes [64, 4096]* |
| §3.2–3.3 why density → 0 | **proved**, from an order bound plus that classification |
| §4 the shape ranking | **measured only, no systematic search** — the least reliable section. The census was found incomplete once: S9 at F = 2 is not dominated at k = 3 and is now scored (§4.2). §4.1's "only intra terms bind" is **proved**, case by case, via the fibre bound (Lean `CrossOrbit`) |
| §5 the additive engine | the allocation formula is **derived**; the ceiling is a bound, and the table is a search |
| §5.6 the mod-12/24 law | **derived**, and verified at every odd prime power c ≤ 83 |
| §5.7 the ceiling table | **derived** from §5.2 with η imported from `aod`; the F = 4 rows follow from the same machinery (see the box after the table) |
| §6.2 the n = 133 example | measured; the comparison is a **search over a hand-specified family**, not an enumeration |
| §5.8 the k = 3 sandwich | a reading of what would be required; no k = 3 certificate exists |
| §6 the escapes | the mechanisms are derived; the **counts are order-of-magnitude**, not proved |
| §7 what it buys | the Ω(n²) threshold follows from §2.1; **the constant and the arithmetic requirement are open** |
| §8 adapting the proofs | a reading, not a rewrite |
| §9 what it says about k = 2 | commentary |
| §10 open items | a to-do list, not results |

Treat this as a design document. Where a claim is measured rather than proved, it is measured over n ≤ 52 and small blocks, which at k = 3 is a very short range.

---

## 1. What transfers verbatim

**The criterion.** Nothing in Oliver's theorem or in the χ argument is 2-specific. For Γ an Oliver chain group acting on [n] and P a nontrivial monotone Γ-invariant property of 3-uniform hypergraphs, non-evasiveness still forces χ((P)_Γ) ≡ 1 (mod q), with χ = 1 exactly when the top layer is trivial. The fixed complex is indexed by unions of **Γ-orbits on 3-subsets** rather than on pairs, so the computation is still 2^t over t orbits and `chi_test.py` needs one line changed.

**The group theory.** Parts B, B′, D and D2 of `enumeration-proof.md`, together with Part 0, are statements about *which groups exist* and about their block structure. None mentions pairs, and they transfer unchanged. *(Parts A and C do not: A's term types are a partition of k and C's counting bound is pair-specific — see §8, which is the authority on the part-by-part status.)* So does the shape space: chain primes (p, q), orbits, matching and foreign blocks, fusion counts F = F_mid·F_top, and the cyclic-layer budget in its corrected form — Lemma C's twist–foreign strip and the exclusion of duplicated foreign primes — which is a *domination* (two foreign orbits of one prime share a diagonal C_r and carry a same-position class of size r, Lemma D2 in its non-permuted form), not a non-existence; F_mid itself does **not** join a pairwise-coprimality budget — at either arity, since the fusion image is a quotient of the layer rather than a subgroup.

**The sandwich.** B_refined ≤ μ\*₃ ≤ B_safe has the same shape, with the same reasons, once the scoring function is replaced.

**And the optimisation transfers too, which is less obvious.** Replacing the scoring function changes which term binds, and one might expect the balance-point analysis of `aod` §3.3 to go with it. It does not: the allocation of n among the parts is the same quadratic optimisation, with the same closed form and — in the generic case — the *same balance points row for row* (§5.2, §5.7). What is k-specific is the map from a part's arithmetic to its efficiency, not what is then done with the efficiencies.

**So the whole apparatus up to and including the optimisation is k-agnostic.** That is worth knowing in itself: it locates everything k-specific in one place, the orbit function.

## 2. The orbit law at k = 3

Everything k-specific lives in the analogue of `orb(c, d)` — the minimum size of a Γ-orbit on 3-subsets inside a single block of size c carrying a twist of order d. Blocks come in two kinds and they behave differently enough to take separately: **prime blocks**, where a clean law holds, and **prime-power blocks**, where it can fail and where the extra question of semilinearity arises at all.

### 2.1 Prime blocks: the law

> **Orbit law (k = 3, c prime, c > 3).** For a block of prime size c with cyclic twist of order d | c − 1, acting as x ↦ ζx on 𝔽_c together with translations,
>
> **orb₃(c, d, 1) = min( c·d / κ , C(c,3) )**, where **κ = 3 if 3 | d, else 2 if 2 | d, else 1.**

*Why.* The translations act on 3-subsets with trivial setwise stabiliser — a nonzero translation fixing a 3-set would make it a union of cosets of a nontrivial additive subgroup, and 𝔽_c has none — contributing a factor c. The stabiliser of a 3-set inside the twist ⟨ζ⟩ is cyclic of order m, acting freely on the nonzero elements and fixing 0; so the 3-set is a union of free m-orbits plus possibly 0, giving m | 3 (if 0 ∉ S) or m | 2 (if 0 ∈ S) — hence m ≤ 3 and m | d, and the largest available is the largest such m dividing d. Orbit size is c·d/m, minimised by taking m as large as possible. ∎ *(The step needing care is that a stabiliser of order m forces the 3-set to be a union of ⟨ζ^{d/m}⟩-orbits — at m = 3 a set {x, ζ′x, ζ′²x} with ζ′ of order 3, at m = 2 a set containing an antipodal pair.)*

**Why c > 3 is needed.** At c = 3 the only 3-subset is the whole block, fixed by every group element; the formula returns 1, but through the C(c,3) cap rather than because the argument applies — the free-translation step fails outright. At c = 2 there are no 3-subsets at all.

**The cap never binds.** An orbit cannot exceed C(c,3), so c·d/κ ≤ C(c,3) is automatic and the min is redundant. The closest case is c = 5, d = 4, where c·d/κ = 10 = C(5,3) and the orbit is all 3-sets.

**Verified exhaustively** over every (c, d) with c ∈ {5, 7, 11, 13, 17, 19, 23} and d | c − 1 — **32 of 32 agree**, covering all three κ regimes. *(Lean, `lean/KUniform.lean`, for **every** k with 1 ≤ k < c and any twist W ≤ 𝔽_c^× of order d: every k-set has orbit at least c·d/θ_k(d) under {x ↦ ux + v : u ∈ W} (`orbit_lower`) and some k-set has exactly that orbit (`orbit_attained`; together `orbit_law`), with θ_k as in `general-k-note.md` §2.2. No hypotheses. Since an orbit never exceeds C(c,k), the min with C(c,k) is automatic: c·d/θ_k(d) ≤ C(c,k) always holds.)*

> **The general shape, which is the useful statement.** For 1 ≤ k < c, **orb_k(c, d, 1) = c·d/θ_k(d)**, with θ_k(d) the largest j dividing d and dividing k or k − 1 (`general-k-note.md` §2.2; Lean `KUniform.orbit_law`). The familiar k = 2 law, cd/2 if 2 | d else cd, is the case k = 2. The twist buys a factor d, and the *only* thing k changes is how much of that factor the stabiliser can give back — at most a factor k. *(The naive max{m ≤ k : m | d} agrees with θ_k for k ≤ 4 and fails from k = 5, `general-k-note.md` §2.2. No min with C(c,k) is needed, for the reason above.)*
>
> **This is the whole reason the density collapses.** orb_k = c·d/θ_k(d) ≤ c(c−1) is O(c²) whatever k is (θ_k ≥ 1 can be 1, so no 1/k saving is guaranteed), while C(c,k) ~ c^k/k!. The numerator does not grow with k; the denominator does.

### 2.2 Prime-power blocks

Two complications arise here and nowhere else: the law can fail outright, and the group has a semilinear part. They are independent and are taken separately.

**Notation, since it matters for what follows.** A block of size c = p^a carries

> **Γ(d, m) := 𝔽_c ⋊ (C_d ⋊ C_m)**,  d | c − 1,  m | a,

where C_d is the subgroup of order d of the multiplicative group 𝔽_c^× ≅ C_{c−1}, and C_m is the subgroup of order m of the Galois group Gal(𝔽_c/𝔽_p) ≅ C_a generated by Frobenius. **Both are subgroups of cyclic groups**, so each is determined by its order alone and C_m automatically normalises C_d — the subgroup of order d being unique. This is a tightly constrained lattice of choices: one divisor of c − 1 and one divisor of a.

Γ(c−1, 1) is the full AGL(1, c) and Γ(c−1, a) the full AΓL(1, c), but those are the *extreme* members. The general configuration takes proper subgroups of both, and §2.1's law is the case **m = 1**.

#### 2.2.1 The affine-line failure, and what actually triggers it

At c = 9 the law of §2.1 overstates by exactly the factor the additive lines cost:

| c = 9, twist d | 1 | 2 | 4 | 8 |
|---|---|---|---|---|
| law would give | 9 | 9 | 18 | 36 |
| actual minimum | **3** | **3** | **6** | **12** |

a factor of 3 throughout — the order of the additive subgroup. But the law **holds at c = 4, 8, 16, 25, 32, 49** (verified). So the trigger is not prime-power-ness; it is the existence of a **3-element additive subgroup** for a 3-set to be a coset of, i.e. **3 | c with c > 3**. At p ≠ 3 no such subgroup exists and the free-translation step of §2.1 survives verbatim. *At general k the analogous poison is p ≤ k with a ≥ 2, so the excluded set grows with k.*

#### 2.2.2 When the Galois part raises the minimum

Passing from Γ(d, 1) to Γ(d, m) multiplies the group order by m, and a larger group fuses orbits, so the minimum can rise. When it does is decidable from (p, a, d, m) alone.

> **Lemma (fusion).** Γ(d, 1) ⊴ Γ(d, m) with quotient C_m, so **every Γ(d, m)-orbit on 3-sets is a union of Γ(d, 1)-orbits**, permuted by C_m with sizes preserved. If a Γ(d, 1)-orbit A has C_m-stabiliser of order t, its Γ(d, m)-orbit has size |A|·m/t. Hence
>
> **min₃(Γ(d, m)) = min over Γ(d,1)-orbits A of |A|·m/t(A)**,
>
> and the minimum is unchanged iff some minimum-size Γ(d, 1)-orbit is fixed by all of C_m. ∎

*Proof.* Normality gives the union and size statements; orbit–stabiliser for C_m acting on the set of Γ(d,1)-orbits gives the size formula. ∎ *(Lean: in general form — \|G·x\| = \|N·x\|·[G : N ⊔ G_x] for N ⊴ G — as `FusionLemma.orbit_card`.)*

> **Theorem.** Let c = p^a, d | c − 1, m | a with m > 1. Then
>
> **min₃(Γ(d, m)) > min₃(Γ(d, 1)) ⟺ p = 2, m = a, gcd(a, 6) = 1, and gcd(d, 6) = 1**,
>
> and the gain is then exactly **q = the smallest prime divisor of a**.

*Sufficiency of each escape — exhibit a C_m-stable minimal orbit.*

- **gcd(d, 6) > 1.** If 2 | d, the set {0, 1, −1} is fixed *pointwise* by every Galois element and has C_d-stabiliser of order 2, so its orbit has the minimal size c·d/2. If 3 | d, the set {1, ζ′, ζ′²} is fixed *setwise*, since ζ′^p again has order 3.
- **p ≥ 3.** Every Galois element fixes 𝔽_p pointwise, and |𝔽_p| = p ≥ 3, so any 3-subset of 𝔽_p is C_m-fixed. (At p = 3 the minimal orbit is the line orbit of §2.2.1, and Galois elements are 𝔽_3-linear, so they permute the lines and that orbit is stable too.)
- **p = 2, gcd(m, 6) > 1.** If 2 | m the subfield 𝔽₄ is C_m-invariant with Frobenius acting as its nontrivial automorphism, so {0, ω, ω²} is stable; if 3 | m the same holds for an order-3 orbit inside 𝔽₈.
- **m < a.** A generator h of the C_m quotient is Frob^i with Frob^i of order m, so gcd(i, a) = a/m and **Fix(h) = 𝔽_{p^{a/m}}, of size ≥ p² ≥ 4**. Any 3-subset of that subfield is fixed pointwise, hence C_m-stable. *So a proper Galois subgroup never gains anything* — the gain requires taking **all** of C_a.

*Necessity.* Assume p = 2, m = a, gcd(a, 6) = 1, gcd(d, 6) = 1, and suppose some Γ(d,1)-orbit were C_a-stable, so some h stabilises a 3-set S and maps to a generator of C_a. Since gcd(d, 6) = 1 no 3-set has a nontrivial C_d-stabiliser, and p = 2 means no 3-set is a union of cosets of an additive subgroup, so **Γ(d, 1) acts freely on 3-sets**; hence h^a ∈ Γ(d,1) fixes S and is the identity, so h has order a. Then h|_S has order dividing both a and 6, and gcd(a, 6) = 1 forces h to fix S pointwise. But m = a gives Fix(h) = 𝔽_2, of size 2 < 3. Contradiction. ∎

*The gain factor.* For C_t ≤ C_a the same computation gives |Fix| = 2^{a/t} ≥ 3 exactly when a/t ≥ 2, so the largest achievable stabiliser is t = a/q with q the least prime divisor of a, and the minimum multiplies by a/t = q. ∎

> **Then impose Oliver's condition, which tightens it once more.** The theorem is about Γ(d, m) as a permutation group; the framework admits only chain groups. Γ₂ = 𝔽_c is forced, so the question is how C_d ⋊ C_m splits into a cyclic middle and a q-group top.
>
> - **d = 1.** C_d ⋊ C_m = C_m is cyclic, so it sits entirely in the middle layer with a *trivial top* — admissible for any m, and the harshest χ condition. But the block is then worth only c·m.
> - **d > 1 and m = a** (which the theorem requires). Frobenius itself acts on C_d by x ↦ x², nontrivially whenever d > 1, so the *generator* of C_a cannot join the middle layer. That does not force **all** of C_a upstairs, and the layer assignment has to be worked out rather than asserted.
>
> > **The split.** Let C_{a′} ≤ C_a be the part of the Galois group that joins the cyclic layer. Its generator is Frob^{a/a′}, which acts on C_d by x ↦ x^{2^{a/a′}} and centralises C_d exactly when **d | 2^{a/a′} − 1**. Given that, Γ₁ = 𝔽_c ⋊ (C_d × C_{a′}) has abelian quotient C_d × C_{a′} over Γ₂, **cyclic iff gcd(d, a′) = 1**; and Γ₁ ◁ Γ because Frobenius normalises C_d and centralises C_{a′}. The remaining quotient is Γ/Γ₁ ≅ C_{a/a′}, which must be the top q-group. So the requirement is not on a itself but on the existence of a suitable split:
> >
> > > **∃ a′ | a with (i) d | 2^{a/a′} − 1, (ii) gcd(d, a′) = 1, and (iii) a/a′ a prime power q^e.**
> >
> > The case a′ = 1 is the branch where all of C_a sits on top, requiring a to be a prime power; it is one branch of several.
>
> **Corollary (Oliver-constrained).** For a block with d > 1, the Galois part raises the minimum **iff p = 2, gcd(a, 6) = 1, gcd(d, 6) = 1, and a admits a split as above** — with q, the top prime, the least prime divisor of a/a′; the gain (the factor of the theorem, which needs m = a) is the least prime divisor of **a**.
>
> > **The gcd(a, 6) = 1 clause is not implied by the split and must be carried explicitly.** A split can exist at an a the theorem excludes: take **a = 10, d = 31**, where a′ = 2 gives a/a′ = 5 prime with 31 | 2⁵ − 1 and gcd(31, 2) = 1 — a perfectly good Oliver chain — yet gcd(10, 6) = 2, so the 𝔽₄ escape of the theorem supplies a Galois-stable minimal orbit and there is **no gain at all**. Any predicate testing only "p = 2, gcd(d, 6) = 1, split exists" therefore over-credits, which by §5.8's trap is the *safe* direction here but still wrong. `k3_galois.py` tests all four conditions.
>
> **a need not be a prime power.** Take **a = 35, d = 31, c = 2³⁵**: since 31 | 2⁵ − 1 divides 2^{35/7} − 1, put a′ = 7 in the cyclic layer, where C₃₁ × C₇ ≅ C₂₁₇ is cyclic (gcd(31, 7) = 1), leaving Γ/Γ₁ ≅ C₅. A genuine Oliver chain, top prime 5, m = a = 35, gcd(35, 6) = gcd(31, 6) = 1 — so the gain applies, with factor 5. **C₃₅ never has to be a q-group; only the part of it left on top does.**
>
> > **This predicate is load-bearing in the unusual direction.** §5.8 records that a k = 3 scoring which under-credits the Galois part is not a loose upper bound but not an upper bound at all, so a predicate admitting *too few* blocks is the dangerous error here — the reverse of the k = 2 situation, where crediting too much is what is safe. Anything enumerating Galois blocks (§4.2's census note on m, §6.1's escape count, §5.7's rows where a Galois block competes, and any k = 3 enumerator) must test the split, not a primality condition on a. **Implemented in `k3_galois.py`**, which the enumerator should import rather than re-derive.
>
> > **Two quantities that are not the same, and this is the next trap.** The theorem's **gain** is lpf(a); the split's **top prime** is q = lpf(a/a′). At a a prime power these coincide, which is why the two are easy to conflate without visible damage. At composite a they diverge, and since §4.3 couples the top prime to every foreign block in the configuration — each needing q | r − 1 — the divergence is usable: at a = 35 the twist d = 31 splits with a′ = 7 giving **q = 5**, while d = 127 splits with a′ = 5 giving **q = 7**, and the gain is lpf(35) = 5 either way. So **the twist choice selects the top prime at fixed block size**, a degree of freedom the naive predicate cannot express, since a = q^e determines q uniquely.
>
> > **Where the distinction actually bites, which is further out than it sounds.** The block sizes it adds are exactly the a coprime to 6 that are not prime powers: **a ∈ {35, 55, 65, …}**, all of which have lpf(a) = 5, so the added blocks are low-gain. But the block size determines n — the shape is n = c = 2^a — so the distinction is not diluted across many n: at **n = 2³⁵** the naive predicate credits gain 1 where the truth is 5, and the bound is a factor of 5 too small, hence not an upper bound. The smallest affected n is therefore 2³⁵ ≈ 3.4 × 10¹⁰, far beyond any table, which is why this is a theorem-statement issue rather than a computational one. The predicate itself is `k3_galois.py`, registered among the companion files of `pending-checks.md`.

> **This phenomenon does not exist at k = 2, and the reason is the whole of it.** Run the necessity argument at k = 2: a stabilising h must fix the 2-set pointwise unless h|_S has order 2, and either way the escape is a k-subset of the fixed field. **Fix(h) ⊇ 𝔽_p always has p ≥ 2 elements, so a 2-subset of it always exists** — {0, 1} when the twist is odd, {1, −1} when 2 | d and p is odd — and it always lies in a minimal orbit. So there is always a Galois-stable minimal orbit and the minimum never moves.
>
> **The general statement: the Galois part can help only when p < k**, since 𝔽_p supplies a k-subset exactly when p ≥ k. At k = 2 that is never; at k = 3 it is exactly p = 2; at k = 4 it is p ∈ {2, 3}, and the excluded set grows with k. *Verified at k = 2 across c = 8, 9, 16, 25, 32, 64, 128 and every twist — the minimum is identical under Γ(d, 1) and Γ(d, a) in all 28 cases, including the c = 32 and c = 128 blocks where the k = 3 minimum rises by 5 and 7.*

> **Scope: everything in §2.2 is about the split groups Γ(d, m), which contain a pure Frobenius.** ΓL(1, c) also has **non-split** subgroups ⟨ζ^e, ζ^i·Frob^j⟩, whose Galois part is coupled to a multiplier. For these, "a k-subset of 𝔽_p is fixed" is no longer an escape, because no group element acts as a pure Frobenius. So the Galois part *can* raise the minimum at p ≥ k, already at k = 2:
>
> - at c = 9, ⟨ζ², ζ·Frob⟩ is regular on 𝔽₉^× (minimum 36 against the split Γ(4, 2)'s 18);
> - at c = 343, ⟨ζ⁵⁷, ζ·Frob⟩ reaches 3087 = 3·orb(343, 6) (`enumeration-proof.md` E‴).
>
> Both verified by orbit enumeration. Whenever the full split group Γ(c − 1, m) is Oliver-admissible it dominates every subgroup, non-split ones included, so nothing changes there. **But where Oliver's condition caps the twist** — a stripped twist, a not-prime-power a with no good split, or the chiral parity restriction — **a non-split group may beat every admissible split one.** At k = 3, under §5.8's under-crediting trap, that is the unsafe direction. A k = 3 enumerator indexed by Γ(d, m) alone is therefore not yet an upper bound; it must also score the non-split subgroups, or prove them dominated under the Oliver constraints. *(`general-k-note.md` §2.3 records the same gap at general k.)*

> **What this buys: the verification problem becomes arithmetic.** No orbit computation is needed to decide whether the Galois part helps at a given block — the answer is a function of (p, a, d, m) alone, and under Oliver's condition of (p, a, d). In particular the gain exists **only in characteristic 2**, only at m = a, and only when gcd(a, 6) = 1 with a admitting the Oliver-constrained layer split above — **which does not require a to be a prime power**: a = 35 with d = 31 splits, as the box on that case shows. (An earlier form of this line said "a prime power with least prime ≥ 5", which is the a′ = 1 branch of the split mistaken for the whole of it.)
>
> *Verified at 16 further (c, p, a, d) combinations* spanning c = 8, 16, 32, 64, 81, 125, 128 — every prediction correct, including the no-rise cases at a = 6 (c = 64) and at p = 3, 5 with a ≥ 3, which the escape clauses alone would not have settled.
>
> **Two clauses are proved but out of computational reach:** that the factor is the *least prime divisor* of a rather than a itself (the testable cases a = 5, 7 are prime, so the two agree; the first distinguishing case is a = 25, c = 2²⁵), and that m < a never gains (first distinguishing case a = 10, c = 2¹⁰, where C(c,3) ≈ 1.8 × 10⁸).

#### 2.2.3 The c = 2^p family: the extreme member, where both subgroups are everything

The Oliver-constrained criterion has a clean family satisfying it at once — and it is the case where **both** subgroups in Γ(d, m) are the whole thing, d = c − 1 and m = a. That is what makes it extreme rather than typical, and worth stating separately from the general criterion.

> **Proposition.** Let p ≥ 5 be prime, and set c = 2^p and M = 2^p − 1 (M need **not** be prime). Then **Γ(M, p) = AΓL(1, c) acts freely on 3-subsets of 𝔽_c**, so every orbit has size c·M·p and
>
> **min₃(Γ(M, p)) = 2^p(2^p − 1)p = p · min₃(Γ(M, 1))** — the Galois part is worth exactly the factor p.

*Direct proof.* |AΓL(1,c)| = c·M·p with c = 2^p. Since p is odd, 2^p ≡ 2 (mod 3), so 3 ∤ M; and p ≥ 5, so 3 divides none of the three factors. It suffices to show no element of prime order stabilises a 3-set, since any element with a stable 3-set has a prime-order power with the same property.
*Order 2:* the point stabiliser C_M ⋊ C_p has odd order, so every involution is a translation, with cycle type 2^{p−1} transpositions. A stable 3-set would be a union of transpositions — impossible, 3 being odd.
*Order ℓ, a prime dividing M:* these are conjugate to multiplications by an element of order ℓ, fixing one point and ℓ-cycling the rest; a stable 3-set would be a union of that fixed point and ℓ-cycles, and ℓ ≠ 2, 3.
*Order p:* by Sylow, these are conjugates of Frobenius, whose fixed field is 𝔽₂; so the cycle type is two fixed points and (c − 2)/p cycles of length p. A stable 3-set needs 1+1+1 (only two fixed points are available) or a single p-cycle (p ≠ 3). Both fail. ∎ *(Lean, `lean/Mersenne.lean`: for any finite field K of characteristic 2 with 2^p elements, p prime and p ≥ 5, a map x ↦ u·x^(2^i) + v (u ≠ 0) that stabilises a 3-subset is the identity (`free`; `free_galois` for `GaloisField 2 p`). No hypotheses. The Lean proof never uses that M is prime: an element with a stable 3-set has its 6th power fixing three points, hence trivial; 3 ∤ |AΓL(1, 2^p)| for odd p ≠ 3, so its square is trivial; an element of order 2 is a translation, and a translation stabilising an odd set is trivial. So **freeness holds for every prime p ≥ 5, Mersenne or not**, and the proposition is stated that way.)*

**This is the Oliver-constrained criterion of §2.2.2 at e = 1.** It asks for p = 2, gcd(a, 6) = gcd(d, 6) = 1 and a layer split, here the a′ = 1 branch a = q^e with q ≥ 5: here p = 2, a = p′ is itself a prime ≥ 5, and M = 2^{p′} − 1 is odd with 3 ∤ M because p′ is odd. Γ₂ = 𝔽_c, Γ₁/Γ₂ = C_M, Γ/Γ₁ = C_{p′} — a genuine Oliver chain with top prime p′. The gain factor is the smallest prime divisor of a = p′, namely p′ itself. **No Mersenne condition is needed.** 2^{p′} − 1 is odd and ≡ 1 (mod 3) for every odd p′, so d = c − 1 is coprime to 6 at every c = 2^{p′} with p′ an odd prime, and so is every divisor of it. The criterion, and the freeness, hold at c = 2^{p′} for every prime p′ ≥ 5 (c = 32, 128, 2048, 8192, …). The one thing primality of M changes is that the middle layer C_M has prime order, which nothing in this section uses.

The direct proof above is self-contained and exhibits the freeness explicitly, which the general argument only implies.

**Verified at both available cases.** c = 32 (p = 5): 992 → **4960**, factor 5. c = 128 (p = 7): the orbit of {0, 1, 3} has size **113,792 = 128·127·7** under Γ(127, 7) and 16,256 = 128·127 under Γ(127, 1) — free, factor 7 exactly, with C(128,3) = 341,376 splitting into exactly 3 orbits.

**Why the extremity matters for reading these numbers.** Both d and m are maximal here, so the family cannot show what happens at intermediate subgroups — and §2.2.2 says the intermediate cases behave *differently*, since m < a never gains at all. A general block chooses one divisor of c − 1 and one divisor of a; the c = 2^p family is the corner of that lattice where both choices are forced.

> **A nontriviality condition, and it bites at p = 5.** The gain is capped by C(c,3), so it is genuine only when c(c−1)a ≤ C(c,3), i.e. **a ≤ (c−2)/6**. At c = 32 this is 5 ≤ 5 — equality, so AΓL(1,32) is *sharply transitive* on 3-sets and the minimum has been pushed as far as it can go. At c = 128 it is 7 ≤ 21, comfortably slack. So p = 5 is the extremal member of the family, not a typical one.

**Connection to the projective primes of Jones–Zvonkin — a shared degree, not a shared condition.** Their projective primes at q = 2 are exactly the Mersenne primes. The contact is only that both families sit at 2-power degrees: this family needs no primality of 2^p − 1. What survives:

- **The supply is not thin in the Mersenne sense.** The members are c = 2^p for p prime ≥ 5, one per prime exponent, so there is no Lenstra–Pomerance–Wagstaff count to invoke. As degrees they are still a density-zero set of block sizes, being powers of 2.
- **It is still the k = 3 instance of the exponential regime** isolated at k = 2 in `arithmetic-of-density.md` §3.5.6 and `literature-findings.md` item 14, because the block sizes are 2-powers rather than values of a polynomial. The boundary between blocks where semilinearity is worth a factor and blocks where it is worth nothing is still drawn by powers of 2; it is not drawn by Mersenne primality.

> **Consequence for the GL-versus-ΓL reading — and J0a is a different question, which this note has elsewhere conflated with it.** Two distinct issues share the neighbourhood:
>
> - **Is the Galois part worth adding?** GL(1, c) against ΓL(1, c) — whether a block should be scored at orb(c, d, 1) or orb(c, d, a). That is what §2.2.2 answers, and the answer flips between arities: inert at k = 2, worth lpf(a) at k = 3 under the stated conditions.
> - **J0a proper, which is whether the stabiliser lies in ΓL(1, c) *at all*.** `enumeration-proof.md`'s Part B has a false step assuming a semilinear stabiliser, and its own extraspecial example — 3^{1+2} ≤ GL(3,7) — is a stabiliser **outside** ΓL(1, c) whose realised minimum exceeds orb(c, d) by a factor 9, **at k = 2**. So J0a is not dormant at k = 2 and never was; what is dormant there is the Galois question.
>
> The first issue is the one this section settles. A k = 3 programme inherits it in a sharp form — the semilinear reading is worth lpf(a) exactly on blocks with p = 2, gcd(a, 6) = 1 and gcd(d, 6) = 1, subject to §2.2.2's Oliver-constrained layer split — and, since larger orbits are *better* for us, that is an opportunity rather than a hazard, but it means the shape space must be indexed by ΓL twists rather than GL twists. It inherits J0a proper too, unchanged and unresolved, exactly as k = 2 has it. *A trap on the way: it is tempting to conclude from a handful of prime-power examples that min₃ is insensitive to the Galois part — that conclusion is false, and the examples suggesting it (c = 8, 9, 16, 25, 27, 49) all satisfy one of the escape clauses above, so a sample chosen for convenience will reliably mislead.*

### 2.3 The three-argument notation, and the law in one formula

The block group is Γ(d, m), so the orbit function should carry the same two parameters. Write

> **orb₃(c, d, m)** := the minimum size of a Γ(d, m)-orbit on 3-subsets of a block of size c = p^a,

so that §2.1's law is orb₃(c, d, 1), and the c = 32 case of §2.2.3 reads **orb₃(32, 31, 5) = 4960** against orb₃(32, 31, 1) = 992.

**Everything above is one formula.** The orbit is |Γ(d, m)| divided by the largest setwise stabiliser of a 3-set, capped by the number of 3-sets:

> **orb₃(c, d, m) = min( c·d·m / κ₃ , C(c,3) )**,  κ₃ = τ · θ · γ,
>
> - **τ = p if p = 3, else 1** — the *translation* stabiliser. A 3-set can be a coset of an additive subgroup only when 3 | c; this is §2.2.1's affine-line degeneracy.
> - **θ = max{ j ≤ 3 : j | d }** — the *twist* stabiliser, §2.1's κ.
> - **γ = m**, except in the rise case of §2.2.2 — p = 2, m = a, gcd(a,6) = 1, gcd(d,6) = 1 — where **γ = a/q** with q the least prime divisor of a.

**Verified: 104 (c, d, m) triples over c ∈ {5, 7, 8, 9, 11, 13, 16, 17, 19, 23, 25, 27, 32, 49}, every divisor d of c − 1 and every divisor m of a — 0 mismatches.**

> **The three factors are the three places a stabiliser can come from**, and reading κ₃ that way is what makes the earlier results one result rather than three. τ is the translations, θ the multiplicative twist, γ the Galois part; the rise case is exactly where γ falls short of m because no minimal orbit is Galois-stable.

> **At k = 2 the third argument is inert**, which is why the k = 2 documents never needed it: `enumeration-proof.md` J0a shows orb₂(c, d, m) = orb₂(c, d, 1) for every m. The same three-factor reading applies there — τ = 2 in characteristic 2 (the translation x ↦ x + 1 swaps a pair, which is `orb`'s `char2` flag), θ = 2 when 2 | d, and γ ≡ m always. **So the k = 2 formula is this one with the Galois factor forced to be trivial**, and the general-k statement is that τ contributes the p-part of k (capped by p^a), θ contributes the largest j | d dividing k or k − 1, and γ is inert exactly when p ≥ k. (The "or k − 1" carries the 0-containing sets — at k = 3 that is exactly the antipodal-pair-plus-origin case — and is where a naive j ≤ k reading first fails, at k = 5; `general-k-note.md` §2.2.)

## 3. Full density at k = 3, and why the constant-density apparatus dies

### 3.1 What full density needs, and the classification of who has it

A block reaches δ = 1 when its whole k-set collection is a single orbit. The property required is **k-homogeneity** — transitivity on k-*subsets* — not k-transitivity, and at k = 3 the two genuinely differ: |AGL(1,8)| = 56 = C(8,3) is far below 8·7·6 = 336, so it cannot be 3-transitive, yet it is transitive on 3-sets. Reaching for 3-transitivity here would be reaching for more than is needed.

> **Theorem (Kantor 1972, building on Livingstone–Wagner 1965).** For n ≥ 6, a 3-homogeneous but not 3-transitive group is **AGL(1,8), AΓL(1,8), AΓL(1,32)**, or contains PSL(2, q) with q ≡ 3 (mod 4). For 3 ≤ n ≤ 5 the possibilities are A₄ (n = 4) and AGL(1,5) (n = 5).

PSL(2, q) is not solvable and Oliver chain groups are, so within this framework:

> **The solvable 3-homogeneous groups of degree ≥ 5 are exactly AGL(1,5), AGL(1,8), AΓL(1,8) and AΓL(1,32)** — degrees **5, 8, 32** and nothing else.

**The computation agrees exactly.** Searching every prime power c ≤ 4096 and every admissible (d, m) for orb₃(c, d, m) = C(c,3):

| c | Γ(d, m) | \|Γ\| | C(c,3) | |
|---|---|---|---|---|
| 5 | Γ(4, 1) = AGL(1,5) | 20 | 10 | stabiliser of order 2 |
| 8 | Γ(7, 1) = AGL(1,8) | 56 | 56 | **sharply** transitive on 3-sets |
| 32 | Γ(31, 5) = AΓL(1,32) | 4,960 | 4,960 | **sharply** transitive; needs the Galois part |

and nothing else in range. Adjoining Frobenius at c = 8 gives AΓL(1,8) of order 168 with stabiliser 3 — still one orbit, so the same δ₃ = 1 by a different route.

**This is where §2.2.3's nontriviality condition comes from.** The c = 2^p family gains a factor q at every member, but the gain is capped by C(c,3), and a ≤ (c−2)/6 holds with *equality* at a = 5 and strictly thereafter. So **c = 32 is the last block at which this framework reaches full density at k = 3**; c = 128 already sits at 1/3.

### 3.2 Why the density nevertheless goes to zero

Full density at three blocks does not save the asymptotics, for a reason that needs no classification.

> Every orbit has size at most |Γ|. A block of size c carries at most Γ(c−1, a) = AΓL(1, c), of order c(c−1)a ≤ c² log₂ c. So δ₃ ≤ c² log₂ c / C(c,3) = **O(log c / c) → 0**.

So the three exceptional blocks are exactly that — exceptions at small c, where c² log c has not yet been overtaken by c³/6. **There is no infinite family, and the classification says why: there cannot be one.**

**The contrast with k = 2 is the point.** There, δ = 1 holds at *every* prime power, because AGL(1, c) is 2-homogeneous — an infinite family, and the reason S1 is trivial at k = 2. The order bound is no obstacle because |Γ| ≈ c² and C(c,2) ≈ c²/2 are the same order. At k = 3 the denominator gains a factor of c and the numerator does not — **but the order bound bites only asymptotically, and it is tight at exactly two degrees.**

> **δ₃ = 1 occurs at exactly five degrees, and every one of them is Oliver.** Reading the classification of §3.1 for *solvable* groups gives **n ∈ {3, 4, 5, 8, 32}**, all prime powers:
>
> | n | group | C(n,3) | Oliver chain | note |
> |---|---|---|---|---|
> | 3 | C₃ | 1 | Γ₂ = Γ₁ = 1, Γ/Γ₁ = C₃ | degenerate: one triple |
> | 4 | A₄ = C₂² ⋊ C₃ | 4 | Γ₂ = C₂², trivial layer, Γ/Γ₁ = C₃ | S₄ is also 3-transitive here |
> | 5 | AGL(1,5) = C₅ ⋊ C₄ | 10 | Γ₁ = C₅ cyclic, Γ/Γ₁ = C₄ | 3-homogeneous, not 3-transitive |
> | 8 | AGL(1,8) = C₂³ ⋊ C₇ | 56 | Γ₂ = C₂³, trivial layer, Γ/Γ₁ = C₇ | **regular** on triples |
> | 32 | AΓL(1,32) | 4960 | Γ₂ = C₂⁵, Γ₁/Γ₂ = C₃₁, Γ/Γ₁ = C₅ | **regular** on triples |
>
> Degrees 6 and 7 fail — C₆ splits the triples 2/6/6/6 and AGL(1,7) splits them 14/21 — and Kantor closes everything above 5 except 8 and 32, the PSL(2,q) branch being insoluble. So S1's analogue is non-empty at k = 3, merely finite.
>
> **Two independent reasons the list stops, and the order bound is the sharper one.** |AΓL(1,c)| = c(c−1)log₂c against C(c,3) ≈ c³/6 permits equality only up to c = 32 and fails from c = 64 on; and at the single intermediate degree it does permit — c = 16, where 960 ≥ 560 — the group is nonetheless *not* 3-homogeneous (orbits 80 and 480). At 8 and 32 the order is met with **equality**, so those two are regular on triples rather than merely transitive: the family stops because it runs out of room, and its last two members fit exactly.

> **And at k ≥ 5 the phenomenon vanishes completely.** Livingstone–Wagner show that for 2 ≤ k ≤ n/2 a k-homogeneous group is (k−1)-transitive, and **for k ≥ 5 it is k-transitive**. Solvable k-transitive groups have degree ≤ 4, so there are no solvable k-homogeneous groups with 5 ≤ k ≤ n/2. **Full density is attainable at infinitely many blocks when k = 2, at exactly three when k = 3, and never when k ≥ 5.**

### 3.3 What this says about `arithmetic-of-density.md` §3

The mod-12 ceilings, the cap_F(η) optimisation and the balance points are a **k = 2 phenomenon resting on a group-theoretic accident** — that solvable 2-homogeneous groups exist at every prime power, so that a block can be handed full density and there is then something to optimise (at k = 3 the analogous groups exist only at degrees 3, 4, 5, 8 and 32, so the accident is finite rather than absent). They are not a general feature of the method, and the k = 3 replacement is not a weaker version of the same analysis but a different one (§4): only intra terms bind, so there is no *term-type* comparison to make — though the allocation between parts survives, with the same balance points (§5.7).

*One degree of freedom that is not hidden in the k = 2 ceilings*: whether a block's twist is read in GL(1, c) or ΓL(1, c). At k = 2 that changes no orbital minimum (§2.2.2's k = 2 case, verified over 28 blocks); at k = 3 it does, and at c = 32 it is the difference between δ₃ = 1/5 and δ₃ = 1. *(This is not J0a, which asks whether the stabiliser is inside ΓL(1, c) at all and is live at both arities — see §2.2.3's box.)*

## 4. The configuration census at k = 3

*The same shapes as `enumeration-proof.md`'s census, keyed by the same S-numbers, asked at k = 3. **Comprehensiveness is not claimed** — this is the k = 2 list re-analysed, not a fresh enumeration, and §10 records what a completeness argument would have to add. S-numbers are append-only, as in the k = 2 documents.*

### 4.1 The structural simplification: only intra terms bind

Measured across every shape below, **the minimum 3-set orbit always lies inside a single block.** The witnesses are (0,1,2), (17,18,25), (22,23,26), (26,27,29) — three points of one block in every case, never a set spread across blocks.

A degree count suggests why. It is only a heuristic, because it assumes cross orbits multiply, which needs each block's translations to act independently; the proof and the counterexample below make this precise:

> An **intra** term is F·orb₃(c, d, m) ≈ F·c·d·m/κ₃ ≤ s·c/κ₃, **quadratic** in n. Every **cross** term — two points in one part and one in another, or one in each of three — is a product of two or three part sizes, hence **cubic** in n. So cross terms exceed intra terms by a factor of order n, and the minimum is an intra term at every configuration with more than one part.

**This is the single largest structural difference from k = 2**, where cross terms routinely bind and most of `arithmetic-of-density.md` §3 is the comparison between intra, within-class-cross and between-orbit terms. At k = 3 that comparison collapses:

> **min₃(configuration) = min over classes of the class's intra term** = min(F_i·orb₃(c_i, d_i, m_i)). *(Proved below, case by case.)*

So the optimisation is no longer a balance between competing term types. It is: **partition n into parts and maximise the smallest part's F·orb₃(c, d, m)**. Since F·orb₃(c, d, m) ≈ s·c·m/κ₃ with s = F·c the part size, a part's value is its *size times its block size* — so the whole problem is to keep the block sizes large, and the parts few.

> **The degree count can be replaced by a fibre bound.** Let A be the part holding two of the three points, and N the elements acting trivially on A. Then **|orbit of S| ≥ |orbit of S ∩ A| · |N-orbit of S|** (Lean, `CrossOrbit.cross_orbit`). In the configurations of this note every block's translations act on that block alone: matching blocks' translations lie in the p-group Γ₂, and foreign blocks' in the cyclic Γ₁. So N moves the third point through at least its block size c′, and a 2 + 1 cross orbit has size at least c′·F·orb₂(c, d) ≥ c′·F·c·d/2. Against this, the pair's class has intra term F·orb₃(c, d, m) ≤ F·c·d·ℓ/κ₃, where ℓ is the Galois gain of §2.2.2: ℓ = lpf(a) when the gain occurs, else 1. So the comparison needs **c′ ≥ 2ℓ/κ₃**:
>
> - **ℓ = 1**: c′ ≥ 2 suffices.
> - **ℓ > 1, third point in a foreign block**: the top prime q divides a and r ≡ 1 (mod q), so c′ = r ≥ 2q + 1 ≥ 2ℓ + 1.
> - **Third point in another block of the same class**: c′ = c is far larger.
> - **ℓ > 1, third point in a different matching class of small 2-power blocks** (c′ ≤ 2ℓ; admissible, cf. `enumeration-proof.md`'s S12): apply the fibre bound the other way round, with A the small class's part. The elements fixing that part pointwise include the translations of the pair's block, which move a pair through c/2 positions in characteristic 2. So the cross orbit is at least s′·c/2 = F′·c′·c/2. That exceeds the small class's own intra term, F′·orb₃(c′, d′, m′) ≤ F′·C(c′, 3), as soon as c/2 ≥ (c′ − 1)(c′ − 2)/6. With c = 2^a, a ≥ 5 and c′ a power of 2 at most 2a, this always holds: at a = 5, c′ ≤ 8 and 7 ≤ 16. The minimum is still an intra term, just not the pair's class's.
>
> The 1 + 1 + 1 type is a product of three such factors. *A fused foreign pair (S9 at F = 2) has diagonal translations, which still act on its own part alone, so both directions of the fibre bound apply to it. Inside the pair, a cross set {(1, x), (1, y), (2, z)} is fixed only by elements that do not swap the blocks and fix z, at most 2 of them, so its orbit is at least r·t ≥ the pair's intra term 2·r·t/θ₃(t) whenever θ₃(t) ≥ 2. When θ₃(t) = 1, −1 is not a twist and the stabiliser is trivial.* *(Two shortcuts do not work here. Counting the third point's whole part s′ instead of its block c′ needs N transitive on that part. And a bound of the form "r ≥ 5 > a" fails for every Galois block, since those have a ≥ 5.)*
>
> **The independence of translations is load-bearing.** For an arbitrary Oliver group the statement fails: diagonal AΓL(1, 32) on two copies of 𝔽₃₂, together with the swap, is a transitive Oliver group on 64 points (2-group 𝔽₃₂ × C₂, then C₃₁, then C₅). Its intra term is 9920 = 2·4960, but the cross set {0, 1} ∪ {0′} is fixed by the diagonal Frobenius and has orbit **1984** (`scripts/diag_cross_orbit.py`). It is not a configuration of this note, because its translations are diagonal.

*Caveat on the census, not on the binding.* The statement above is about which term binds within a configuration; that the census of §4.2 lists every admissible configuration is a separate claim, and is the measured one (§10 item 1).

### 4.2 The census

> **What m is, and what value it takes in each row.** Recall Γ(d, m) from §2.2: **d | c − 1** is the order of the multiplicative twist and **m | a** is the order of the Galois subgroup, where c = p^a. Two facts fix m throughout the table, so it is never a free parameter in practice:
>
> - **A foreign block has prime size**, so a = 1 and **m = 1 is forced**. Every foreign entry below is orb₃(r, t, 1), and the only choice there is the q-power twist t.
> - **On a matching block, intermediate values are useless.** §2.2.2 shows a proper Galois subgroup (1 < m < a) never raises the minimum, because the fixed field 𝔽_{p^{a/m}} then has at least p² ≥ 4 elements and supplies a stable 3-set. So **the only values worth writing are m = 1 and m = a**, and m = a is worth taking only under the Oliver-constrained criterion of §2.2.2 — p = 2, gcd(d, 6) = 1, and a admitting the layer split there — at a cost analysed in §4.3.
>
> So in the rows below: **m = 1 everywhere except S1 and S2**, where m ∈ {1, a} and the choice is the subject of §4.3. Where a row writes orb₃(c, d, m) without fixing m, both readings are live and §4.3 decides between them.


| # | Shape | Status at k = 3 | Binding term | δ₃ behaviour | change from k = 2 |
|---|---|---|---|---|---|
| **S1** | one matching block, n = c = p^a | exists at every prime power | orb₃(c, c−1, m), **m ∈ {1, a}** | **≈ 6/(κ₃n) → 0**, except at c ∈ {3, 4, 5, 8, 32} where δ₃ = 1 (§3.1); measured 0.2000 at n = 32 without the Galois part, 1.0000 with it | **Large.** At k = 2 this shape is δ = 1, the trivial full-density case. At k = 3 it is the *best* shape but no longer full: c(c−1)/κ against C(c,3) |
| **S2** | fused matching, n = F·c, c = p^a | exists, same condition | F·orb₃(c, d, m), **m ∈ {1, a}** | ≈ **6/(κ F n)**, so small F wins; measured 0.0333 at n = 46 (F = 2), 0.0171 at n = 39 (F = 3) | Same shape, same supply condition. F = 2 is now clearly optimal within the shape, where at k = 2 the 1/F ranking is the same but the constants differ |
| **S3** | matching + outside, n = c + r\* | exists, same condition | usually the **foreign** block: orb₃(r, t, 1) with t a q-power | measured **0.0080** at n = 36 (q = 3, t = 9) and **0.0027** at the same n with q = 2, t = 2 | **Loses to S2**, and the margin is set by the foreign twist, not by the split |
| **S4** | two matching + outside, n = 2c + r\* | exists | the **foreign** block, orb₃(r, t, 1) | measured **0.0020** at n = 35 (q = 3, t = 3) | Same as k = 2 in that the foreign block is the weak point; the margin is wider |
| **S5** | top-layer-fused matching + outside | exists | as S4 | — | The S5/S7 distinction survives unchanged: which layer holds the swap, hence which twist is available |
| **S6** | two outside blocks | exists | the weaker of orb₃(r_i, t_i, 1) | measured **0.0027** at n = 36 | **Changed from k = 2**, where it is capped by 1/(√m₁+√m₂)² and wins nowhere. At k = 3 it is just "two foreign blocks", scoring like S3 with both twists constrained |
| **S7** | middle-layer-fused matching + outside, **any F** | exists | orb₃(r, t, 1) when the foreign twist is small | measured 0.0013 at n = 33 | Same shape; a small foreign twist is punished harder, orb₃ being linear in d with no C(c,2) cap to rescue it. **The F-split survives the arity.** At k = 2, F = 2 carries 10/24 and F = 4 carries 2/24 — F = 4 setting the ceiling at n ≡ 11 (mod 12) alone. At k = 3 the mod-3 obstruction of §5.7's box moves it: F = 2 at d = 12 sets class 11 and F = 4 at d = 2 sets class 7. The κ_c = 3 tie at class 11 stands, in a column that is not the binding one. `general-k-note.md` §4 extends this to every k ≥ 3 |
| **S8** | bottom-layer-fused matching | **killed, D1** — argument survives | — | — | D1's inequality strengthens: F·C(c,3) < C(Fc,3) needs only F < F³, a wider margin than k = 2's F < F² |
| **S9** | fused outside block, any layer | **exists; dominated at k = 2** (Lemma D2 caps it at n^{3/2}/2). **At k = 3: dominated for F ≥ 3, NOT dominated at F = 2** | F = 2: 2·orb₃(r, t, 1) | F = 2 raises `b3_census` at 77 of 1,666 rows n ≤ 2000 (single pair beside one matching block), by up to 1.94×, and at 24 more with the wider placements of §10 item 1 | **Changed.** D2's k = 2 kill is the same-position class (r pairs at F = 2), and a 3-set needs three blocks for a same-position class. For **F ≥ 3** that class has C(F,3)·r members, so the class scores at most min(C(F,3)·r, F·r(r − 1)) = O(n^{5/3}); `s9_k3_check.py`-style comparison finds it below `b3_census` at every n ≤ 2000. At **F = 2** the pair scores like a doubled foreign block. Built and checked: n = 78 = 32 + 2×23\* (q = 11) has least 3-orbit **506** against the census's 312; n = 63, 65, 221 likewise (`s9_witness_orbits.py`, `s9_witness_78.py`). Now scored in `mu3_menu.py`. It does not raise any §5 class ceiling (`ceiling_rederive3.py --s9`, n ≤ 6000) |
| **S10** | outside block with r = q, any F | **killed** — argument survives | — | — | The twist-collapse of D2q is about layers, not pairs, so it carries to k = 3 verbatim |

### 4.3 Where the Galois part enters the census, and what it costs

The third argument of orb₃ is not decoration in the census: it changes one row dramatically and constrains every other row that shares a configuration with it.

**It can only help a matching block.** A foreign block has prime size, so a = 1 and m = 1 forced — the Galois part does not exist there. So m > 1 is available exactly on p-characteristic blocks of proper prime-power size.

**S1 is where it pays, and it pays enormously.** At n = c = 2^a with gcd(a, 6) = 1 (a prime ≥ 5, say; not every prime power — a = 9 fails), §2.2.2's twist condition is met automatically: d = c − 1 = 2^a − 1 is odd, and 3 ∤ 2^a − 1 because a is odd, so gcd(d, 6) = 1 without further hypothesis.

| n = 2^a | orb₃(c, c−1, 1) | **orb₃(c, c−1, a)** | C(n,3) | δ₃ |
|---|---|---|---|---|
| 32 (a = 5) | 992 | **4,960** | 4,960 | **1.0000** |
| 128 (a = 7) | 16,256 | **113,792** | 341,376 | 0.3333 |
| 2,048 (a = 11) | 4,192,256 | **46,114,816** | 1,429,559,296 | 0.0323 |
| 8,192 (a = 13) | 67,100,672 | **872,308,736** | 91,592,417,280 | 0.0095 |

**n = 32 attains δ₃ = 1** — the whole of C(32,3) in a single orbit. That is the k = 3 analogue of S1's δ = 1 at k = 2, and unlike k = 2 — where it holds at every prime power — it holds at only five n, of which 32 is the largest and 8 the only other at which the group is regular on triples, because the gain factor q = a grows only logarithmically while C(c,3)/c² grows linearly. §2.2.3's nontriviality condition a ≤ (c−2)/6 is the same statement seen from the other side.

> **The cost: the Galois part fixes the top prime, and every foreign block in the configuration then pays for it.** Using C_a on top forces Γ/Γ₁ to be a q-group with q | a, so **q is the configuration's top prime**. Lemma B′ then requires every foreign block's twist to be a power of *that* q, i.e. **q | r − 1** for every foreign r in the configuration.
>
> This is a genuine coupling with no k = 2 counterpart, because at k = 2 the Galois part buys nothing (J0a) and so is never worth spending a top prime on. Worked at a = 5, so q = 5:
>
> | foreign r | 5 \| r − 1 | twist t | orb₃(r, t, 1) |
> |---|---|---|---|
> | 11 | yes | 5 | 55 |
> | 31 | yes | 5 | 155 |
> | 41 | yes | 5 | 205 |
>
> All admissible, but all weak: **the twist is stuck at t = 5 whatever r is**, so the foreign block contributes only 5r/κ₃ — **linear in n**. So a configuration that spends its top prime on the Galois gain typically gets a superb matching block and a foreign block that immediately becomes the binding term.
>
> **But "typically" is the right word, and the exception is instructive — see §6.2.** The twist is stuck at t = 5 only because 25 ∤ r − 1 for those r. Choosing the foreign block from the primes with **r ≡ 1 (mod q²)** instead of merely r ≡ 1 (mod q) lifts the twist to q² for no extra size, and the trade can then come out positive. At n = 133 = 32 + 101 it does: 101 − 1 = 4·25, so t = 25 and the foreign block scores 2525 rather than 505, which is enough to make the Galois part worth a factor of 2.5 overall. **The coupling is a strong presumption against combining the two, not a prohibition** — it costs a specific congruence condition on r, and the condition is satisfiable.

**Consequence for the ranking.** The Galois part is worth using **usually only in a pure-matching configuration** — S1, or S2 with F a power of the same q. The moment a foreign block is present, fixing q to a prime dividing a is normally a bad trade: q must be small enough to divide a, hence far too small to give the foreign block a twist of order r **unless r is chosen from the thinner set with q^e | r − 1 for some e ≥ 2** (§6.2). This is the first place in the census where a choice that improves one part actively damages another, and it is why S1's δ₃ = 1 at n = 32 does not propagate to *most* composite n — but at the n where the congruence can be met, it partially does.

### 4.4 The shifted-prime condition survives, and it is what separates the shapes

**The ranking is S1 > S2 > S3 ≈ S6 > S4, S5, S7**, and the separation is not about how n is split. It is about **which blocks are foreign** — and, by §4.3, about whether the configuration can afford to spend its top prime on the Galois part.

> **Lemma B′ is k-independent**, so a foreign block's twist still lies in the top q-group and is therefore a **q-power divisor of r − 1**. Its intra term is orb₃(r, t, 1) ≈ r·t/κ, so reaching Ω(r²) needs **t of order r** — the same shifted-prime condition as at k = 2, and the same θ = 1 endpoint.

**Measured, and the effect is large:** the same shape at the same n, differing only in the choice of top prime, gives

| n = 36, `17 + 19*` | q = 3, t = 9 | q = 2, t = 2 |
|---|---|---|
| min₃ | **57** | **19** |
| δ₃ | 0.0080 | 0.0027 |

A factor of three, entirely from the arithmetic of 18 = 2·3².

**The tempting reading — that k = 3 "reduces to binary Goldbach" — is wrong, and wrong in an instructive way.** What changes at k = 3 is that the *term-type* comparison disappears: only intra terms bind, so there is nothing to trade against anything. **The allocation problem remains** — parts share a fixed n and the objective is a minimum — and its solution is not equal parts, because the parts have unequal efficiencies (§5.2). The balance point is in fact the same as k = 2's (§5.7). What does **not** change is the shifted-prime requirement, because that comes from Lemma B′ and the layer structure, not from the pairing.

**Which n escape it.** Only the pure-matching shapes:

- **S1**, at n a prime power;
- **S2**, at n = F·c with c a prime power and F = F_mid·F_top > 1;
- more generally, configurations whose parts are *all* p-characteristic for one p, i.e. n a sum of powers of a single prime with admissible multiplicities.

> **What makes those density-zero is a bounded cofactor, not the rarity of the shape.** S2 *exists* at every non-prime-power n — F is an arbitrary integer carried by the cyclic layer, so take c = Q(n), the largest prime-power divisor (`arithmetic-of-density.md` §2.1). What is rare is its being any good: its efficiency falls like 1/F, so it escapes the foreign block only where the cofactor n/Q(n) is small, and bounded cofactor times the prime powers is a density-zero set. The k = 2 form of this is `aod` §6.5, and the argument is arity-independent — §5.3's efficiency table has the fused row falling like 1/F at k = 3 exactly as at k = 2. **Every other n needs at least one foreign block, hence a shifted prime**, so the supply question at k = 3 is the k = 2 question over again — Bateman–Horn for the matching parts, shifted primes for the foreign one — with only the intra-versus-cross comparison removed — the balance-point analysis itself survives unchanged (§5.7).

> **Consequence for §7's constants.** The S3 row's n²/(4κ) tacitly assumed t of order r, i.e. a safe-prime-like foreign block. Without that assumption the row is r·t/κ, which is n^{1+θ} at best and can be as small as Θ(n) when the only available q-power divisor of r − 1 is 2. The constants below are therefore **conditional on the same shifted-prime input as the k = 2 ceilings**, and only S1 and S2 are unconditional.

## 5. The additive engine at k = 3

*The counterpart of `arithmetic-of-density.md` §3. There the engine does two things at once: it decides which of three competing term types binds, and it allocates n among the parts. **At k = 3 only the first disappears** — intra terms always bind (§4.1) — while the allocation survives as the same quadratic optimisation, with the same closed form and, generically, the same balance points row for row (§5.7). So the difficulty relocates into a single per-part quantity rather than vanishing. Written fresh rather than transported; the sandwich discussion is at the end as §5.8, and the escapes have their own section (§6).*

### 5.1 The objective

A configuration partitions n into parts sᵢ = Fᵢcᵢ, and by §4.1

> **m\*₃(configuration) = minᵢ Fᵢ·orb₃(cᵢ, dᵢ, mᵢ).**

There is no *term-type* comparison in the k = 2 sense — no intra-versus-cross trade to resolve — but there **is** an allocation problem, because the parts share a fixed budget n and the objective is a minimum. Spending n on one part starves the others, and since the parts have unequal efficiencies the optimum is **not** equal parts: §5.7 tabulates the balance points, which turn out to coincide with k = 2's.

### 5.2 Part efficiency, and the closed form

Define the **efficiency** of a part as its value per unit of size squared:

> **e := F·orb₃(c, d, m) / s²**,  s = F·c.

This is the k = 3 analogue of `aod` §3.3's η, and it plays the same role: it strips out the size so that what remains is a property of the part's arithmetic alone. Then vᵢ = eᵢsᵢ², and maximising min vᵢ subject to Σ sᵢ = n is a one-line optimisation — set all vᵢ equal, so sᵢ ∝ 1/√eᵢ — giving

> **m\*₃ ≈ n² / (Σᵢ 1/√eᵢ)²,  attained at sᵢ = n·(1/√eᵢ) / Σⱼ(1/√eⱼ).**

Three things follow immediately.

- **Fewer parts is better, always.** Each additional part adds a positive term to Σ 1/√eᵢ. This is §4's ranking, now with a reason rather than a measurement.
- **The formula is the same shape as `aod` §4.2's two-foreign-block cap** 1/(√m₁ + √m₂)², which is not a coincidence: that cap is the k = 2 instance of the same allocation argument, arising there only in the one shape where two parts have to share the budget without a cross term to compensate.
- **Balance is by efficiency, not by size.** Equal parts are optimal only when the efficiencies are equal. A low-efficiency part should be made *larger*, not smaller — it needs more size to reach the same value.

### 5.3 The efficiency of each kind of part

| part | value | efficiency e | range |
|---|---|---|---|
| matching, no Galois | c·d/κ₃ | **d / (c·κ₃)** | ≤ 1/κ₃, with equality at full twist d = c − 1 |
| matching, with Galois | c·d·m/κ₃ | **d·m / (c·κ₃)** | can **exceed 1**; at c = 32, d = 31, m = 5 it is 4960/1024 ≈ **4.84** |
| fused, F blocks of size c | F·orb₃(c,d,m)/(Fc)² | **orb₃(c,d,m) / (F c²)** | falls like 1/F — fusion costs efficiency |
| foreign, prime r | r·t/κ₃ | **t / (r·κ₃)** | = η₃/κ₃ where **η₃ := t/(r−1)** is the shifted-prime efficiency |

**The whole difficulty of the engine sits in the last row.** A matching block can always take its full twist, so its efficiency is 1/κ₃ — a bounded quantity decided by two congruences (τ = 3 iff 3 | c, θ by d mod 6). A foreign block's efficiency is η₃/κ₃, and **η₃ = t/(r − 1) with t a q-power** is exactly the shifted-prime quantity of `aod` §3.6. Everything conditional in the k = 3 picture enters here and nowhere else.

> **The Galois row is what has no k = 2 counterpart.** At k = 2 every part has efficiency ≤ 1 (the cap C(c,2) is attained at full twist), so the allocation is a competition among bounded quantities. At k = 3 a Galois block can have e ≈ 4.84, so it wants to be made *smaller* than its share — and since it is also the part that fixes the top prime (§4.3), the allocation and the arithmetic are coupled in a way they are not at k = 2.

### 5.4 The two-part ceiling

For a matching block c and a foreign block r, with efficiencies 1/κ_c and η₃/κ_r,

> **m\*₃ ≤ n² / (√κ_c + √(κ_r/η₃))²**,

which at κ_c = κ_r = 1 and η₃ = 1 is **n²/4**. That is the k = 3 ceiling for the two-part shape, and it has the same functional form as `aod` §3.3's cap_F(η) at F = 1 — η/(1 + √η)² — with δ replaced by m\*₃/n².

**The by-class version of this is §5.7.** What follows is the unconstrained statement; the ceiling per residue class, with the η values imported from `aod` §3.3, is tabulated there.

**The ceiling is not approached**, because c and r are not free: c must be a prime power, r a prime, and t a q-power divisor of r − 1. Best two-part configurations found by direct search:

| n | c | r | q | t | matching value | foreign value | m\*₃ | δ₃ |
|---|---|---|---|---|---|---|---|---|
| 30 | 19 | 11 | 5 | 5 | 114 | 55 | 55 | 0.01355 |
| 90 | 43 | 47 | 23 | 23 | 602 | 1081 | 602 | 0.00512 |
| 133 | 32 | 101 | 5 | 25 | 992 | 2525 | 992 | 0.00259 |
| 250 | 101 | 149 | 37 | 37 | 5050 | 5513 | 5050 | 0.00196 |

against a ceiling of n²/4 = 225, 2025, 4422, 15625. So the engine runs at roughly a quarter of ceiling, and the shortfall is arithmetic: either η₃ < 1 or the sizes cannot be put where the allocation wants them.

> **The n = 133 row is computed without the Galois part and so understates it.** With m = 5 the matching block rises from 992 to 4960 and the foreign block binds at 2525 — see §6.2, which is this section's allocation problem worked at a single n.

### 5.5 What the engine needs from number theory

Reading §5.3 off, the engine consumes exactly two arithmetic inputs:

1. **A matching block of prescribed size**, i.e. n's decomposition into prime powers with an admissible coprimality budget. This is `aod` §3.5's Bateman–Horn material, unchanged.
2. **A foreign prime with η₃ bounded below**, i.e. r − 1 carrying a q-power divisor of order r. This is `aod` §3.6's shifted-prime ladder, unchanged, and it is the same **θ = 1 endpoint** — η₃ bounded below is exactly the bounded-cofactor regime.

**What it does *not* consume** is the *term-type* comparison of `aod` §3.2 — which of intra, within-class cross and between-orbit binds — since at k = 3 the answer is always "the intra term of the weakest part". **Everything else survives**: there are still ceilings by residue class (§5.7), still the mod-12 keying of those ceilings with §5.6.3's mod-24 refinement inside the cut-taking regime, and the balance points are literally k = 2's. What looked at first like the disappearance of the whole optimisation is the disappearance of one of its two ingredients.

> So the k = 3 engine is **the k = 2 engine with the *term-type* comparison removed and everything else intact** — the allocation, its balance points and the supply questions all survive — which is the precise form of the claim that k = 3 is not arithmetically easier (§4.4). The simplification is real but it is in the combinatorics, not the number theory.

### 5.6 The mod-12 and mod-24 structure, and how S4 / S5 / S7 change

*The Bateman–Horn systems are unchanged — same polynomials, same singular series, so `aod` §§3.4–3.5 transfer with nothing to re-derive. What changes is the congruence law governing a matching block's twist, and with it the competition between the three-part shapes. This subsection covers only that.*

> **What that competition is worth, at both arities.** The S4 / S5 / S7 comparison determines which shape realises the *three-part family*. At k = 2 the two-part S7 at F = 4 holds the ceiling at n ≡ 11 (mod 12) only; on the other odd classes the winner is S7 at F = 2 at full twist — a shape inside this comparison. (At k = 3 the reachable ceilings of §5.7's box put F = 2 at class 11 and F = 4 at class 7.) So read §5.6.4 as settling the internal order of the three-part shapes at class 11, and as identifying the class winner elsewhere.

#### 5.6.1 The block's own class: c mod 3 now leads

At k = 2 an odd block at full twist always reaches its cap: orb(c, c−1) = C(c,2) exactly, because c − 1 is even and the halving is exactly compensated. **At k = 3 there is no such identity**, because κ₃ takes three values rather than two:

> **orb₃(c, c−1, 1) = c(c−1)/3 if c ≡ 1 (mod 3), and c(c−1)/2 otherwise.**

So a block with 3 | c − 1 is **penalised by a factor 3/2 before any fusion**, purely for having a twist divisible by 3. This has no k = 2 counterpart — there, a larger twist is never worse — and it is the first place the mod-3 class of the block enters at all.

#### 5.6.2 The cost of a cyclic-layer fusion

The other congruence effect concerns the **odd part** of c − 1. **A cyclic-layer fusion does not force the twist down to it** — z^F is the full twist, at either arity (`aod` §3.2.3) — so the table below is the *price of the cut where a configuration takes it*, not a price of fusion; the price of fusion itself is Lemma C's foreign coupling. Writing 2^v ‖ c − 1:

> | | cost of cutting to the odd part |
> |---|---|
> | **k = 2** | **2^{v−1}**, always |
> | **k = 3** | **2^{v−1}** if 3 ∤ c − 1; **2^v** if 3 \| c − 1 |

so the cut is one factor of two *more* expensive exactly on the blocks already penalised by §5.6.1. **Verified at every odd prime power c ≤ 83** — the verification is of the orb₃ ratio arithmetic, which stands independently of whether any fusion forces the cut.

#### 5.6.3 The combined law, mod 12

Putting the two together for c coprime to 6:

| c mod 12 | v | 3 \| c − 1 | full-twist value | cut cost | verdict |
|---|---|---|---|---|---|
| **11** | 1 | no | c(c−1)/**2** | **1** | **best: full value and free fusion** |
| 7 | 1 | yes | c(c−1)/3 | 2 | penalised twice over |
| 5 | ≥ 2 | no | c(c−1)/2 | 2^{v−1} ≥ 2 | good value, costly fusion |
| 1 | ≥ 2 | yes | c(c−1)/3 | 2^v ≥ 4 | worst on both counts |

**and mod 24 refines it *for a block that has taken the cut***, because v is not determined by c mod 12: c ≡ 11 and 23 (mod 24) both have v = 1 and are the good class; c ≡ 5 (mod 24) has v = 2 while c ≡ 17 has v ≥ 3 (v = 4 at c = 17, v = 3 at c = 41), so their fusion costs differ by a factor of at least two.

> **The contrast with k = 2 is a narrowing — inside the cut-taking regime only.** Since no fusion forces the cut at either arity, this comparison governs configurations that *take* it; the per-block congruence content that applies unconditionally at k = 3 is §5.6.1's mod-3 penalty. Within the cut-taking regime: at k = 2 the good class is **c ≡ 3 (mod 4)**, every one of c ≡ 3, 7, 11 (mod 12) equally good since only v matters, while at k = 3 the class c ≡ 11 (mod 12) is strictly better than c ≡ 7 because the mod-3 penalty separates them. So the governing modulus rises from 4 to 12, with mod 24 pinning v except at c ≡ 17 (mod 24), where it gives only v ≥ 3. **Gotcha: none of this keys the *ceiling* table, at either arity.** That is mod 12 (`aod` §3.3.4), and a mod-24 refinement appearing there is a sign the cut has been assumed forced.

#### 5.6.4 What this does to S4 versus S5 versus S7

*Internal order only — see the note at the head of §5.6 for what that does and does not settle.*

The three-part shapes differ, as at k = 2, in **where the block swap lives** — and therefore in which of two costs they pay.

- **S7** (swap in the *cyclic* layer): the layer keeps the full twist, subject only to Lemma C's strip against the foreign prime — and **q is free**, so the foreign block may choose the top prime that maximises its own η₃. S7 pays nothing on the matching side.
- **S5** (swap in the *top* layer): the twist is untouched, so the matching block keeps its full value — but **q = 2 is forced**, so the foreign twist is the 2-part of r − 1 and η₃ is whatever that gives.
- **S4** (no fusion): two separate matching blocks, so neither cost, but by §5.2 an extra part is an extra term in Σ 1/√eᵢ.

**The matching-side ratio is 1 : 1 at every c and both arities**, neither shape paying a twist cut, so S7's free q decides outright wherever Lemma C does not bite. Inside the cut-taking regime the trade has the same shape at both arities and differs in magnitude: at k = 2 the ratio S5 : S7 is 2^{v−1}, so at c ≡ 3 (mod 4) it is 1 and S7 wins on the free q; at k = 3 it is 2^{v−1} or **2^v**, so:

| c mod 12 | S5 : S7 on the matching side | who wins |
|---|---|---|
| 11 | 1 : 1 | **S7** — equal blocks, and S7 gets a free q |
| 7 | 2 : 1 | S5's block is twice S7's, against a q = 2 foreign block |
| 5 | 2^{v−1} : 1 | S5 by 2 or more |
| 1 | 2^v : 1 | S5 by 4 or more |

> **S7 wins its side everywhere**, so the narrowing of the c ≡ 3 (mod 4) escape to c ≡ 11 (mod 12) applies only inside the cut-taking regime (half of odd blocks giving S7 its free-q win at k = 2, a quarter of the blocks coprime to 6 at k = 3, S5's advantage one factor of two larger on the rest). S5's remaining case is the one where the matching twist shares a prime with the foreign block, so that Lemma C strips S7's layer while S5's top-layer swap leaves the twist alone. Whether S5 converts turns on finding r with a large 2-part of r − 1 — the Fermat-like supply of `aod` §4.3.

**Not done here, deliberately:** the density and existence counts for these classes. The Bateman–Horn systems are identical to k = 2's, so `aod` §§3.4–3.5's supply analysis applies verbatim and there is nothing to re-derive; what would need redoing is only the *ceiling* comparison, which at k = 3 is the allocation formula of §5.2 rather than cap_F(η).

### 5.7 The ceiling table by residue class

*The counterpart of `arithmetic-of-density.md` §3.3.5. The additive systems and their local obstructions are identical to k = 2's, so the **η column is imported unchanged**; what is recomputed is the ceiling it implies.*

**The reported quantity.** δ₃ = m\*₃/C(n,3) tends to 0 (§3.2) and is useless as a class invariant. The quantity that is asymptotically constant is

> **β₃ := m\*₃(n) / n²**,

the k = 3 analogue of δ. (At k = 2, δ = m\*/C(n,2) ≈ 2m\*/n², so β₂ = δ/2 in these units — worth keeping in mind when comparing columns.)

**The ceiling.** By §5.2, β₃ = 1/(Σᵢ 1/√eᵢ)². With a matching part of efficiency 1/(F·κ_c) and a foreign part of efficiency η₃/κ_r, where **η₃ = t/(r − 1) = η/2** on the k = 2 convention,

> **β₃ = 1 / (√(F·κ_c) + √(κ_r/η₃))².**

| n mod 12 | shape | η | **s\*/n**, κ_c = 2 | s\*/n, κ_c = 3 | **β₃** (κ_c = 2) | β₃ (κ_c = 3) | k = 2 cap (δ) |
|---|---|---|---|---|---|---|---|
| 0, 4, 6, 10 | S3, two parts | 1 | 0.50000 | 0.55051 | **0.12500** | 0.10102 | 0.25000 |
| 2, 8 | S3, two parts | 1/3 | 0.36603 | 0.41421 | **0.06699** | 0.05719 | 0.13397 |
| 1, 9 | S7 at F = 2 | 1 | 0.58579 | 0.63397 | **0.08579** | 0.06699 | 0.17157 |
| 3, 7 | S7 at F = 2, entangled | 1/2 | 0.50000 | 0.55051 | **1/16 = 0.06250** | (5 − 2√6)/2 = 0.05051 | 0.12500 |
| 5 | S7 at F = 2 | 1/3 | 0.44949 | 0.50000 | **0.05051** | 0.04167 | 0.10102 |
| 11 | S7 at F = 4 ‡ | 1/3 | 4 − 2√3 = 0.53590 | 2 − √2 = 0.58579 | **0.03590** | (3 − 2√2)/6 = 0.02860 | 0.07180 |

> **‡ At κ_c = 3 the class-11 row is a tie between F = 2 and F = 4, and the tie is exact.** β₃ = 1/(√(F·κ_c) + √(κ_r/η₃))² is **symmetric in its two terms**, and at that residue they swap: F = 2 with η = 1/6 gives the pair {√6, √12}, and F = 4 with η = 1/3 gives {√12, √6}. Identically the same value, not a numerical coincidence. At κ_c = 2 the pairs are {2, √12} and {√8, √6}, which differ, and F = 4 wins strictly. So the k = 2 optimum survives at k = 3 everywhere except this one cell, where it becomes a tie — and only in the κ_c = 3 column.

> **The F = 4 rows follow from the k = 3 machinery with nothing new assumed, which is worth stating because it was flagged as open.** Three things transfer verbatim. The **parity constraint** — at odd n with c odd and r an odd prime, F·c + r = n forces F even — is arithmetic of the decomposition and mentions no arity. The **mod-8 supply mechanism** likewise: the shape determines r mod 8 from n mod 8, and v₂(r − 1) follows — carried by the shape alone, with no condition on c mod 4 (`aod` §3.3.4a). And the **η values** are the same, since η₃ = η/2 uses the same twist t and the same prime r, so that derivation applies unchanged. What differs is only the cap formula, and there the arity enters as the extra √κ inside each term.

> **At κ_c = 2 the transfer is exact rather than merely parallel:** β₃ = 1/(√(2F) + √(2/η))² = **cap_F(η)/2**, a monotone transform of the k = 2 cap. So the entire joint optimisation over (F, η) has the *same* argmax at k = 3 as at k = 2 — same fusion counts, same efficiencies, same residue classes — with every value halved. The κ_c = 3 column is not a monotone transform, which is why the class-11 tie appears there and nowhere else.

> **The identity in the κ_c = 2 column.** Every row satisfies **β₃ = cap_F(η)/2** exactly, and the algebra is one line: 1/(√(2F) + √(2/η))² = ½·η/(1 + √(Fη))². So in the generic case — matching twist not divisible by 3, foreign twist coprime to 6 — **the k = 3 ceiling is exactly half the k = 2 ceiling as a fraction of n²**; equivalently, since β₂ = δ/2, the two are *equal in absolute terms*: **m\*₃ ≈ m\*₂ at the ceiling.** That is not a coincidence but a restatement of §4.1: at both k the binding term is a block's intra term, of order c², and only κ differs.
>
> **The balance point is *not* the middle, and in the generic column it is exactly k = 2's.** The share column reports **s\*/n**, the *part's* fraction of n — for a fused rung that is F·c/n, so it is twice `aod` §3.3.5's c/n column, which reports the block. Converted to the same units, the κ_c = 2 balance points are **identical to k = 2's row for row** (0.50000, 0.36603, 0.58579, 0.50000, 0.44949, …), which is forced: the allocation sᵢ ∝ 1/√eᵢ depends only on the ratio of efficiencies, and the factor of two relating β₃ to cap_F cancels out of it. So k = 3 does **not** flatten the balance towards equal parts.
>
> **What does move it is the mod-3 penalty**, and it moves it *away* from the middle rather than towards it: a κ_c = 3 matching block is less efficient, so by §5.2 it needs a **larger** share — 0.55051 against 0.50000, 0.63397 against 0.58579. The one row where it lands exactly on 1/2 is class 5.
>
> **The κ_c = 3 column is the mod-3 penalty of §5.6.1**, applying whenever the matching block has 3 | c − 1. It costs between about 15% and 22% depending on the row, and it has no k = 2 counterpart — there is no third column at k = 2 because κ₂ has only one value on an even twist.

**The F = 4 row resolves what would otherwise be a provisional reading of the odd rows.** At k = 2 those rows turn on a tie between the fused and unfused three-part rungs — cap_B(1/4) = cap_C(1/2) identically, a coincidence at η = 1/2 and nowhere else — and on which c mod 8 the argmax sat, with §5.6.4's S5 : S7 matching ratio able to disturb it. At k = 2 class 11's ceiling is set by the two-part F = 4 shape, outside the tie; at k = 3 the box below moves it to F = 2 at d = 12, still a two-part shape. On the class {3, 7} the winner is S7 at F = 2 at full twist, settled at k = 2 by an independent scan of real configurations per residue class; the k = 3 cells inherit the same (F, η) with η₃ = η/2, giving β₃ = 1/16 at κ_c = 2.

> **Read these as ceilings of the family, exactly as at k = 2.** They say what the balanced shape guarantees in the class, not what n can achieve: a single Galois block reaches β₃ ≈ 4.84 (§5.3) and n = 32 reaches β₃ = 4.84 outright, far above every row. The rows are floors for m\*₃, not bounds on it.

> **Which column a class can actually use is fixed mod 3, and at five classes it is not the bold one.** The κ_c = 2 column needs 3 ∤ c − 1, i.e. **c ≡ 2 (mod 3)** for a prime block, and the κ_c = 3 column has c ≡ 1 (mod 3). The foreign prime is then pinned: r ≡ n − F·c (mod 3). The efficiency pins it too. With r − 1 = d·q^e and q ≥ 5, a row with d ∈ {2, 4} needs **r ≡ 2 (mod 3)**, and a row with d ∈ {6, 12} needs **r ≡ 1 (mod 3)**. Reading each row's (F, d) against the class gives:
>
> | n mod 12 | κ_c = 2 cell | κ_c = 3 cell | best reachable, family ceiling β₃ |
> |---|---|---|---|
> | 0, 6 | **obstructed** (r ≡ 1, needs 2) | reachable | 1/(√3 + √2)² = **0.10102** |
> | 4, 10 | reachable | obstructed | **1/8** |
> | 1 | **obstructed** | reachable | **0.06699** (κ_c = 3, F = 2) |
> | 9 | reachable | obstructed | **0.08579** |
> | 2, 8 | reachable (F = 3, d = 2) | reachable (F = 1, d = 6) | **0.06699** |
> | 3 | reachable | obstructed | **1/16** |
> | 7 | **obstructed** at F = 2 | reachable | **1/18 = 0.05556**, κ_c = 2 at **F = 4, d = 2** (= cap₄(1)/2), above the κ_c = 3 cell's 0.05051 |
> | 5 | reachable | obstructed | **0.05051** |
> | 11 | **obstructed** at F = 4 | reachable, 0.02860 | **(2 − √3)/8 = 0.033494**, κ_c = 2 at **F = 2, d = 12** (= cap₂(1/6)/2; F = 2 forces r ≡ 1 mod 4 there, hence 4 \| d) |
>
> `ceiling_rederive3.py` over n ∈ [10⁴, 2·10⁴] attains every number in the last column to within 0.1%: 0.10100, 0.12499, 0.06697, 0.08577, 0.06696, 0.06246, 0.05553, 0.05050 and 0.03348. Each cell the table marks obstructed falls short there, and none of them is close. **So the k = 3 class ceilings are the last column, not the bold one**, and the k = 3 global constant is **(2 − √3)/8 ≈ 0.03349 at n ≡ 11 (mod 12)**, not (7 − 4√3)/2 ≈ 0.03590. The extremal class is unchanged, but it is set by a different shape: the two-part F = 2 rung at d = 12, not F = 4. The obstruction is local. It does not come from thin supply, and it has no k = 2 counterpart, because at k = 2 nothing ties the efficiency to c mod 3. Prime-power blocks (c = 3^a, or 2^a in the wrong class) escape it, but they are density-zero, like every other escape.

### 5.8 What the sandwich would look like at k = 3

*The k = 2 framework runs on B_refined ≤ μ\* ≤ B_safe with the gap coming from exactly one place. The gap is different at k = 3, and the k = 2 SAFE cap does not transfer. Recorded because a k = 3 implementation would otherwise have to rediscover all three points.*

**First, n = 133 is fallback-free.** At k = 2, "fallback" means Lemma C strictly reduces a matching block's twist, i.e. the twist shares a prime with a foreign block. At n = 133 the matching twist is 31 and the foreign prime is 101, and gcd(31, 101) = 1, so **Lemma C never bites** — refined and safe scorings agree there. The configuration is also consistent in the new sense of §4.3: the Galois part needs q = 5 and the foreign twist needs q = 5, and both are met by the *same* q. Nothing is credited that the group cannot deliver.

**But k = 3 adds a second fallback axis, with no k = 2 counterpart.** The Galois gain is a property of a single block — it depends on that block's a — while **the top prime is global**. A configuration with matching blocks 32 (a = 5) and 128 (a = 7) would be credited orb₃(32, 31, 5) and orb₃(128, 127, 7) by any per-block scoring, but q would have to be both 5 and 7. That credit is unachievable, and such configurations are fallback configurations in the k = 3 sense. A certificate would need conditions ruling them out **alongside** the Lemma C ones — the two axes are independent, since one is about twists sharing primes with foreign blocks and the other about Galois parts disagreeing on q.

**Second, and more seriously: the k = 2 SAFE cap does not transfer.** SAFE works at k = 2 because **orb(c, c−1) = C(c,2) exactly** — at full twist the crude bound is attained, so F·C(c,2) is tight except where Lemma C bites, which is what keeps the sandwich narrow. At k = 3 that fails: C(c,3) ≈ c³/6 against an achievable c·d·m/κ₃ ≤ c(c−1)a/κ₃ ≈ c², so a C(c,3)-style cap **over-credits by a factor of order c/(6a)** and the sandwich would be a factor of n wide — useless.

> **The sharper statement is §3.1 again, in a third role.** C(c,3) is attained exactly at c ∈ {5, 8, 32}. So the three solvable 3-homogeneous blocks are precisely the blocks where the naive SAFE cap is tight, and nowhere else. The classification that limits full density is the same one that limits how crude a safe scoring can afford to be.

**So SAFE and REFINED largely collapse into each other at k = 3.** A usable safe scoring would have to be F·min(c·d·m/κ₃, C(c,3)) — essentially the true formula rather than a crude over-credit — and the residual gap is not Lemma C's twist-stripping but the global-q coupling above.

> **A soundness trap worth naming before anyone writes the code.** A k = 3 SAFE that simply *ignores* the Galois part — by analogy with k = 2, where it is provably inert (J0a) — would credit orb₃(c, d, 1). That is **smaller** than the achievable orb₃(c, d, a) by a factor of q on the blocks of §2.2.2. It is not a loose upper bound; it is not an upper bound at all. Any k = 3 scoring must carry m, which is why §2.3's notation takes three arguments.

## 6. The escapes

*The counterpart of `arithmetic-of-density.md` §4. An **escape** is a configuration that exists at only a thin set of n but, where it exists, beats what the balanced family of §5 guarantees. At k = 2 the escapes are the Fermat and safe-prime routes, reaching O(n/log n) values. At k = 3 there are three, and one of them has no k = 2 counterpart at all.*

### 6.1 The Galois escape

**The move.** Hold the partition fixed and turn on the Galois part: replace Γ(d, 1) by Γ(d, a) on a matching block. By §2.2.2 this multiplies that block's value by q = the least prime divisor of a, and by §5.2 it multiplies the block's efficiency by the same factor — so the block can be made *smaller* and the rest of n reallocated.

**Why it is an escape rather than a routine improvement.** It is available only when p = 2, gcd(d, 6) = 1 and a admits §2.2.2's layer split, so the matching block must be 2^a with gcd(a, 6) = 1 and a admitting §2.2.2's split — the blocks 32, 128, 2048, 8192, … together with the composite-a blocks the split admits (a = 35 among them), a set of density zero. The twist condition gcd(d, 6) = 1 is automatic for d | 2^a − 1 with a odd, so it thins nothing further. And it comes with the coupling of §4.3: taking it fixes the top prime at q, and every foreign block in the configuration then needs q | r − 1.

**So it is a trade, and the congruence decides it.** With only q | r − 1 the foreign twist is generically t = q and the block contributes q·r, linear in n — the Galois gain on one part is paid for by crippling the other. With **q² | r − 1** the twist is q² and the trade comes out positive. §6.2 works the smallest case.

**Count.** To beat a class ceiling β·n² both parts must reach it. The Galois block's value is at most c²·a, so c ≫ n/√(log n); the foreign block's value is r·t/κ₃ ≤ n·t, so t ≥ β·n, i.e. r − 1 = u·q^e with bounded cofactor u ≤ 1/β and q | a, q ≤ log n. (r ≡ 1 (mod q²) alone gives t = q², a value linear in n — enough at n = 133, not asymptotically.) So the escape needs a ∈ {5, 7, 11, 13, 25, 35, …} (O(log x) choices), and r from a set with O((log x)²) members per bounded u. It reaches **O((log x)³) values of n ≤ x** — polylogarithmic, far thinner than the k = 2 escapes' O(x/log x), and it lives at small n like n = 133. *(Corrected 2026-11-28: the earlier count used r ≡ 1 (mod q²) with Dirichlet's positive proportion, which gives t = q², not t of order r.)*

### 6.2 The Galois escape, worked: n = 133

*The escape of §6.1 at a single n, and the cleanest instance of the pattern: the partition is held fixed and the Galois twist is added, which is only worth doing because a congruence on the foreign prime happens to be satisfiable.*

**The configuration.** n = 133 = 32 + 101, with the chain

| layer | contents | requirement |
|---|---|---|
| Γ₂ | 𝔽₃₂, translations of the 32-block | 2-group ✓ |
| Γ₁/Γ₂ | C₃₁ (twist of the 32-block) × C₁₀₁ (translations of the 101-block) | cyclic: gcd(31, 101) = 1 ✓ |
| Γ/Γ₁ | C₅ (Frobenius of 𝔽₃₂) × C₂₅ (twist of the 101-block) | 5-group ✓ |

so p = 2 and **q = 5**. The scores are orb₃(32, 31, 5) = **4960** = C(32,3) — the sharply-transitive block of §3.1 — and orb₃(101, 25, 1) = **2525**, verified by direct orbit computation. Cross terms are cubic and nowhere near binding, so **min₃ = 2525** and δ₃ ≈ 0.0066.

**Without the Galois part the same split gives only 992**, since orb₃(32, 31, 1) = 992 < 2525. So the Galois part is worth a factor of 2.5 here — and this is a case where §4.3's warning does *not* bite. Normally spending the top prime on the Galois gain cripples every foreign block; here it does not, because 5 is exactly the prime whose square divides 100.

> **The design principle, which is what makes the example work.** Fix the 32-block. Then q = 5 is forced, so Lemma B′ requires **5 | r − 1** and the foreign twist is the 5-part of r − 1. If one asks only for 5 | r − 1, the generic case is 25 ∤ r − 1, giving **t = 5** and an intra term of just **5r** — linear in r with a tiny constant. To beat the 32-block's cap of 4960 that way needs r > 992, hence n > 1024; but every unit spent on r is a unit not spent on the matching side, and the density C(n,3) grows as n³. So the foreign block is either too small to contribute or too large to afford.
>
> **The way out is to ask for r ≡ 1 (mod 25) rather than mod 5**, which lifts the twist to t = 25 and the intra term to 25r — a factor of five for no extra size. That is the whole content of the example:

| r | r − 1 | t | orb₃(r, t, 1) | n = 32 + r | min₃ | δ₃ |
|---|---|---|---|---|---|---|
| 11 | 1 mod 5 | 5 | 55 | 43 | 55 | 0.00446 |
| 41 | 1 mod 5 | 5 | 205 | 73 | 205 | 0.00330 |
| 71 | 1 mod 5 | 5 | 355 | 103 | 355 | 0.00201 |
| **101** | **1 mod 25** | **25** | **2525** | **133** | **2525** | **0.00659** |
| 131 | 1 mod 5 | 5 | 655 | 163 | 655 | 0.00092 |
| 151 | 1 mod 25 | 25 | 3775 | 183 | 3775 | 0.00376 |
| 251 | 1 mod 125 | 125 | 31375 | 283 | 4960 (capped) | 0.00133 |

The mod-5 rows decay steadily; **r = 101 jumps by a factor of four over its neighbours** purely on the arithmetic of 100 = 4·25. Going further to r ≡ 1 (mod 125) overshoots — at r = 251 the foreign block scores 31,375 but the 32-block's cap of 4960 now binds, and the extra 150 points of n have bought nothing. So the target is to **match the foreign block's intra term to the matching block's cap**, and r ≈ 199 would be ideal; 101 is the best prime below the crossover and gives the largest δ₃ in the family.

**Against the alternatives at n = 133.** A search over configurations with at most two matching and at most two foreign parts:

| configuration | min₃ |
|---|---|
| **32 + 101\*, q = 5, m = 5** | **2525** |
| 2 × 43 + 47\*, q = 23 | 1081 |
| 2 × 37 + 59\*, q = 29 | 888 |
| 7 × 19 fused, no foreign | 798 |
| 32 + 101\*, q = 5, no Galois | 992 |
| 32 + 101\*, q = 2 | 202 |

The near-balanced split 43 + 43 + 47 is second and loses by more than half. Worth noting that **133 has no balanced two-part split into prime powers at all** — the options are {2, 131}, {5, 128}, {8, 125}, {32, 101}, and of those {8, 125} is inadmissible (two matching blocks must share one p, but 8 is a 2-power and 125 a 5-power), {2, 131} dies on the size-2 block, and {5, 128} forces 5 to be the foreign block, worth 10.

> **Caveat, and it is a real difference from k = 2 — now half-closed.** At k = 2 this kind of statement is backed by `mu_enumerate_v3.py`, which enumerates the whole shape space, plus `brute.py` as an independent check. **`mu3_menu.py` (2026-09) is the counterpart, and it goes exactly half the distance**: it scores *every shape in §4.2's census* at every n in a range and writes `b3_census`, replacing "best in the family searched by hand at one n" with "best over the census, systematically". What it does **not** do is close §10 item 1, because the census is not known to be complete at k = 3 — §4 re-analyses the k = 2 shape list rather than deriving one. So **B₃^census ≥ μ\*₃ requires the census to be complete, which is open**, and the column is named `b3_census` and never `mu3`.
>
> **Which way the inequality runs, since it is easy to state the wrong half.** Two directions with two different hypotheses:
>
> > **μ\*₃ ≥ B₃^census** given that every census shape is **realisable** by an Oliver group (the Part E analogue, which at k = 3 has no counterpart to the GAP battery);
> > **μ\*₃ ≤ B₃^census** given that the census is **complete**, which is §10 item 1 and open.
>
> So the useful reading is the first: `b3_census` is a **lower** bound on μ\*₃ modulo realisability, and the open completeness question is what stops it being an upper one. Neither hypothesis is established at k = 3, which is why the column is named for what it is.
>
> *What is sound in it is the scoring.* The orbit law is proved (Lean `KUniform.orbit_law` at prime blocks) and verified on 104 triples; and §4.1's "only intra terms bind" is proved by the fibre bound, so a configuration's score is min over classes of F·orb₃ with **no term-type comparison at all** — which is why the enumerator is short where the k = 2 one is long. *Independently reproduced on writing it:* every value in §6.2's table (orb₃(32,31,5) = 4960, orb₃(32,31,1) = 992, orb₃(101,25,1) = 2525, and all seven r-rows), and the full-density degrees of §3.1 — 5, 8 and 32 attain C(c,3) while 16 does not, Kantor's classification showing up in the arithmetic rather than being assumed by it.
>
> > **One defect found in the first run, and it is §4.3's own warning made concrete.** The script credited a Galois part of order m without requiring m to be a power of the top prime q — but the Frobenius sits in the **top layer**, which is a q-group, so it must be. At **295 of 306** rows crediting m > 1, the top prime was something other than 5 while a 32-block was credited m = 5. Fixed; **266 rows fell, all downward**, and n = 133 did not move, because there q = 5 = m is exactly the coincidence §6.2 is about. *That the error was an over-credit rather than an under-credit is the dangerous direction here — §5.8 records that a k = 3 scoring which under-credits the Galois part is not a loose upper bound but not an upper bound at all, and the mirror of that is that an over-credit is not a loose lower bound either.*


### 6.3 The full-density blocks

By §3.1 the blocks c ∈ {5, 8, 32} are 3-homogeneous, so a single such block has orb₃ = C(c,3) and efficiency far above anything else available: at c = 32 with the Galois part, e ≈ 4.84 against a typical matching block's 1/2. **n = 32 attains β₃ = 4.84 outright**, against the largest class ceiling, 0.125.

This is the k = 3 analogue of S1's δ = 1 at k = 2 — with the difference that at k = 2 it holds at *every* prime power and is therefore not an escape at all but the main term, while at k = 3 Kantor's classification makes it a list of five degrees, only two of them (8 and 32) regular on triples. **A phenomenon that is generic at k = 2 becomes an escape at k = 3**, which is the sharpest single illustration of what changes between the two.

**Count: three values of n, plus whatever they contribute as blocks inside larger configurations.** As a whole-n shape it is finite; as a *block* it feeds §6.1, since c = 32 is both 3-homogeneous and the smallest Galois block.

### 6.4 The Fermat escape (S5)

Unchanged in mechanism from `aod` §4.3: putting the block swap in the top layer forces q = 2, so the matching twist survives intact but the foreign twist is the 2-part of r − 1, and η₃ is large only when r = 2^a·u + 1 with u small. That is O(log n) candidates per n, hence O(n/log n) values reached.

**What changes at k = 3 is the size of the prize**, by §5.6.4: the matching-side ratio S5 : S7 is 2^{v−1} at k = 2 but 2^v when 3 | c − 1, so the escape is worth one factor of two more on those blocks — and correspondingly the class where S7 wins for free narrows from c ≡ 3 (mod 4) to c ≡ 11 (mod 12).

### 6.5 What the escapes do not change

All three are thin — O(n/log n) or finite — so none of them moves the asymptotic picture of §3.2: β₃ is bounded by the class ceilings of §5.7 for almost all n, and δ₃ = β₃·6/n → 0 regardless. Their role is the same as at k = 2: they are why the ceiling table is a statement about *what the balanced family guarantees* rather than about what n can achieve, and they are where the largest computed values live.

## 7. What the k = 3 statement buys

The dimension-threshold reading survives even though the density does not:

> **Any nontrivial monotone 3-uniform property all of whose members have fewer than m\*₃(n) edges is fully evasive**, and m\*₃(n) = Ω(n²).

*The matching upper bound is O(n² log n), not O(n²)* (this rests on J0a′ for primitive blocks, `general-k-note.md` §1, proved at k = 3 for every p against the stand-alone semilinear block, modulo the cited classifications of Huppert and Suprunenko): a block group inside AΓL(1, c) has order at most c² log c, and the Galois factor's gain is the least prime divisor of a, which is unbounded. Ω(n²) is the side the evasiveness statement uses and is clean; the log rides on the upper bound only. **And the upper bound needs J0a′**, that a non-semilinear primitive Oliver block group never wins. At k = 2 the flat SAFE cap covered this. At k = 3 it is now proved for a block standing alone (`general-k-note.md` §1); configurations that cut the semilinear twist remain to be checked.

That rules out every sparse property — the same service BBKN's Ω(n log n) performs at k = 2, and the same reason it is worth having despite being o(C(n,k)). It is a different quantity from Black's weak evasiveness, which bounds queries without producing a threshold, so the two do not compete.

> **The constant follows from §5's allocation formula, up to which shape n admits.** m\*₃ ≈ n²/(Σ 1/√eᵢ)², so
>
> | n admits | best shape | m\*₃(n) ≈ | β₃ | conditional on |
> |---|---|---|---|---|
> | a prime power | S1 | **n²/κ₃**, and **C(n,3) at n ∈ {3, 4, 5, 8, 32}** (§3.1) | 1/κ₃ | nothing |
> | n = 2c, c a prime power | S2 at F = 2 | **n²/(2κ₃)** | 1/(2κ₃) | nothing |
> | n = c + r\*, r prime | S3 | **r·t/κ₃**, i.e. n^{1+θ} at best | per §5.7 | **the shifted-prime condition** (§4.4) |
>
> with κ₃ ∈ {1, 2, 3, 6} as in §2.3, and m ∈ {1, a} chosen per §4.3. **Only the first two rows are unconditional**, and both need n of a special multiplicative form, so they cover a density-zero set. For general n the bound is n^{1+θ}, and reaching Ω(n²) needs θ = 1 — the same endpoint as the k = 2 ceilings. The escapes of §6 exceed every row here where they apply, and are why the ceiling table is a statement about the balanced family rather than about n.
>
> **The arithmetic requirement is the k = 2 requirement, minus the term-type comparison.** What k = 3 removes is the choice of *which kind of term* binds: only intra terms do. It does **not** remove the allocation between parts, which by §5.7 has the same balance points as k = 2, nor the shifted-prime condition, which comes from Lemma B′ rather than from the pairing (§4.4). So general n still needs a foreign block with a large q-power divisor of r − 1, and `aod` §§3.5–3.6's supply analysis transfers essentially intact.

## 8. Adapting the proofs, part by part

| part of `enumeration-proof.md` | at k = 3 |
|---|---|
| **Part 0** (shape space) | **unchanged**; the picture proof's step 1 and step 2 are about chunks and blocks, not pairs |
| **Part A** (orbits and crosses) | **restructured**: a 3-set meets the chunks in a partition of 3, so there are *three* term types (3+0+0, 2+1+0, 1+1+1) rather than two — but by §4.1 only the first ever binds, so the min is over the 3+0+0 terms alone |
| **Part B, B′** (per-orbit classification) | **unchanged** — statements about blocks |
| **Part C** (valency recursion) | **needs redoing**: the counting bound B₀ is pair-specific; the analogue would bound μ\*₃ by a partition-only quantity, and the two-part reduction would need re-verifying |
| **Part D, D2** | D1's margin widens (F < F³ rather than F < F²). **D2 is a domination statement, not an exclusion**, and at k = 3 it **only partly transfers**: fused outside blocks at F ≥ 3 are dominated (same-position triples, O(n^{5/3})), but at **F = 2 they are not** and are scored as a census shape (§4.2's S9 row) |
| **Part E** (value formula) | **replace orb by orb₃(c, d, m)** and add the 1+1+1 cross term Fᵢcᵢ·Fⱼcⱼ·F_lc_l. The within-class cross term splits into sub-cases by how the 3-set distributes across the F blocks; these have not been worked out, and by §4.1 none of them binds |
| **Part E′, E″** (collapse) | **structure survives, but the fallback question gains a second axis** — Lemma C's strip, *and* the global-q coupling between per-block Galois gains (§5.8). The k = 2 SAFE cap does not transfer |
| **Part F** (search is bounded) | **easier**: orb₃ ≤ c(c−1)·m/κ₃ (with m ≤ a the Galois order; c(c−1)/κ₃ off the Galois blocks) caps each part harder than C(c,2) does, so the feasibility criterion tightens; the constant has not been re-derived |
| **Part G** (nested towers) | **unchanged** |
| **`aod` §3** (ceilings) | **partly transfers.** The *term-type* comparison does not (§4.1) and neither do the δ constants (§3). The ceilings by residue class (keyed mod 12), §5.6.3's mod-24 refinement of the cut cost, and the balance points all do — recomputed as §§5.6–5.7, with β₃ = m\*₃/n² replacing δ |
| **`aod` §3.5–3.6** (supply) | **transfers intact.** Lemma B′ is k-independent, so a foreign block's twist is still a q-power divisor of r − 1 and the shifted-prime ladder still governs it (§4.4). The θ = 1 endpoint is still what Ω(n²) needs at general n. Nothing here needs re-deriving |
| **`aod` §4** (escapes) | **transfers with one addition** — §6. The Fermat escape survives with a larger prize (§6.4), the full-density blocks shrink from an infinite family to three (§6.3), and the **Galois escape is new** (§6.1) |
| **`aod` §6** (finite shape space) | **transfers with different constants**; the feasibility criterion needs re-deriving from orb₃ |

## 9. What this says about k = 2, read backwards

The exercise was partly a fresh-eyes pass, and four things about the k = 2 programme look different from here.

1. **The *constants* are contingent; the *optimisation* is not.** δ = 1/4 and the values in the mod-12 ceiling table exist because solvable 2-homogeneous groups happen to exist at every prime power — a fact about that classification, not about evasiveness, and at k = 3 the corresponding family is finite, just degrees 3, 4, 5, 8 and 32 (§3.1). But the allocation those constants come out of survives verbatim, balance points included (§5.7). `aod` §3 currently reads as though the optimisation is the heart of the method; it is more accurate to say the optimisation is what you get to do *once* 2-homogeneity has handed you a full-density block — and that it is the block, not the optimisation, that k = 3 takes away.
2. **Blocks of size 3^a are a k = 2 luxury.** They are penalised at k = 3 by a mechanism the k = 2 documents already contain in another guise — the additive subgroup structure that Lemma C's a > 1 case worries about, reappearing as §2.2.1's affine lines. That the same structure shows up as an *obstruction* one dimension up is a hint that it is load-bearing, and worth watching at k = 2 too.
3. **The Galois part is invisible at k = 2, and not for a deep reason — and J0a is dormant at k = 2 as well, though for a different reason again.** §2.2.2 shows the minimum on 2-sets is unchanged by *adding* the Galois part at every block, because the fixed field 𝔽_p always contains a 2-subset; at k = 3 that fails exactly in characteristic 2, and the question acquires teeth. So if the k = 2 shape space were ever indexed by ΓL rather than GL twists, nothing would change, which is worth knowing. **J0a proper is a different and still-live question at k = 2**: it asks whether a block's stabiliser lies in ΓL(1, c) at all, and Part B's own 3^{1+2} ≤ GL(3,7) example shows a stabiliser outside it beating orb(c, d) by a factor 9 at k = 2. The two were conflated in earlier drafts of this note; the k = 3 finding is about the first, and leaves the second exactly where the k = 2 documents have it.

4. **The arithmetic difficulty is not the price of chasing constant density.** It is tempting to think it is — drop the constant, and the number theory should get easier. It does not: §4.4 shows the shifted-prime condition survives at k = 3 in full force, because it comes from Lemma B′ rather than from the pairing. What k = 3 removes is the term-type comparison, not the supply question and not the allocation.

## 10. Open, if anyone takes this further


**Small-n values of the max–min on triples (`small-numbers.md`; `mu_small_settings.g`, `mu_products_lb.g`).**
- **Exact for n ≤ 10** (`mu_small_settings.g`; `mu_from_class_list.py` at 10): C(n,3) at n = 3, 4, 5, 8; 10 at n = 6; 14 at 7; 28 at 9; 40 at 10.
- **Lower bounds for 11 ≤ n ≤ 19**, from soluble transitive groups and two-part products (`mu_products_lb.g`): 55, 12, 52, 42, 30, 80, 136, 24 and 114 at n = 11 through 19. At n = 16 the transitive groups of degree 16 were not in the list.
- **Under A_n:** 5 at n = 6 and 7 at n = 7, against 10 and 14 under S_n.
- **M\*_OCR is exact at n = 6**: 12 under S₆ and 8 under A₆ (`burnside-ring-view.md` §7.11).
- **No 𝔽₂-acyclic OCR property has turned up at n = 6.** The search was an enumeration at e_max = 12 (`ocr_small.py` EMAX=12), cut off at 560 s after 2,206 properties. `ocr_homology_fast.py` checked 1,032 of them, and none is 𝔽₂-acyclic (`outputs/ocr_triples6_e12_f2.jsonl.gz`). The earlier random sample of 903 also had none.

1. **Establish completeness of the census.** §4 re-analyses the k = 2 shape list; it does not show that list is exhaustive at k = 3. What a completeness argument would need: that Parts B, B′, D1, D2 still classify the admissible blocks (they are k-independent, so this should be routine), plus a k = 3 analogue of Part 0's step 3 — and, specifically, a bound ruling out configurations so unequal that a **cross** term binds after all, which §4.1's degree count makes unlikely but does not exclude at small n. Locating the crossover between the quadratic intra term and the cubic cross terms is the concrete first step. **The census was in fact incomplete: S9 at F = 2 is not dominated at k = 3** (§4.2's S9 row). It is now scored in `mu3_menu.py`: beside a fused matching class F×c, beside a further single foreign block, or as two pairs under one joint swap. Those wider placements raise a further 24 rows. Other combinations, such as three or more pairs or two single foreign blocks with a pair, are not scored. **Building a k = 3 enumerator over the whole shape space** — `mu3_menu.py` now covers the *census*, which is what §6.2's "optimal" needed, but the completeness gap above is untouched by it — is the other half of the same item.
2. ~~Prove the orbit law's stabiliser step~~ **Done**: for prime blocks at every k (Lean `KUniform.orbit_law`), and the lower bound at prime-power blocks (`KUniformPP.orbit_lower`). (§2.2.2's criterion *is* proved necessary as well as sufficient; what remains untested there are the two clauses out of computational reach — the gain factor being the least prime divisor of a, first distinguishable at a = 25, and m < a never gaining, first distinguishable at a = 10.)
3. **Redo Part C** — the partition-only bound and its two-part reduction are the only genuinely pair-specific piece of the structural chain.
4. **Decide whether the threshold statement is new.** Black's framework does not produce dimension thresholds, and no other k ≥ 3 work found so far does; but the k = 2 literature is deep enough that a threshold statement may exist in some form.
5. The ceiling table's odd rows are settled (§5.7), with the mod-3 column rule of the box after the table. At k = 3, class 11 is set by the two-part F = 2 shape at d = 12, because F = 4 is obstructed mod 3 in the κ_c = 2 column; at k = 2 it is set by F = 4; the class {3, 7} is S7 at F = 2, η = 1/2, β₃ = 1/16 in the κ_c = 2 column, inherited from the settled mod-12 k = 2 keying (`aod` §3.3.4).
   **The table is now measured rather than only derived** — `ceiling_rederive3.py` (2026-09) scans real configurations under a generic-family filter and takes the per-(class, κ_c) sup, the k = 3 counterpart of `ceiling_rederive.py`. Over n ∈ [7000, 14000]: **no cell is exceeded**, and **every one of the twelve classes attains its tabulated ceiling to within 0.1% in exactly one κ_c column** (classes 2 and 8 in both). Ten of the twenty-four cells fall short, and they are precisely the *other* column at each class — e.g. class 0 reaches 0.10100 against 0.10102 at κ_c = 3 but only 0.06697 against 0.12500 at κ_c = 2, which is the κ_c = 2 sup landing on the **η = 1/3 value** rather than the η = 1 one.
   **This is answered in the box after §5.7's table: every unreachable cell is obstructed mod 3, not thin.** The question as it was first put — **whether each class's unreachable column is arithmetically obstructed or merely thin in supply** — arose because at class 0, κ_c = 2 the η = 1 entry needs r − 1 = 2·q^e with q ≥ 5, which looked like a supply condition of the safe-prime family; the box shows it is obstructed mod 3 (r ≡ 1 there, where d = 2 needs r ≡ 2). Distinguishing the two cases is what a k = 3 analogue of `aod` §3.3.8's escape analysis would do, and it is the concrete form of "whether the arity-agnostic transfer has a k = 3 subtlety not visible at k = 2".
6. **Convert §6's escape counts** from representation counts to counts of n, as `aod` §4.3 does. They are currently order-of-magnitude.
7. **J0a′ at k = 3** (primitive blocks are semilinear-optimal; `general-k-note.md` §1). It is **proved for odd p**, by the progression lemma plus Huppert's theorem with an enumeration of the four exceptional degrees. For **p = 2** it is also proved: by component counts, equilateral triples when the scalar field has even degree, and an order count for the primitive extraspecial case. That count cites the structure theorem for primitive solvable linear groups. **Open:** configurations that cut the semilinear twist below its stand-alone value.
8. **k ≥ 4.** The orbit law generalises — with the twist factor being the largest j | d dividing k or k − 1, not the naive max{m ≤ k : m | d}, which fails from k = 5 (`general-k-note.md` §2.2) — so the same analysis runs; the threshold degrades to Θ(n²) against C(n,k) throughout, and the shape ranking presumably inverts further.

## 11. The results in limit language

*In the vocabulary of `orbital-evasiveness-notes.md` §§12.1–12.2. There are three candidate statistics here, and they behave differently:*
- *the density δ₃ = m\*₃/C(n,3), the coefficient constant proper;*
- *β₃ = m\*₃/n², §5.7's class invariant;*
- *the exponent log m\*₃/log C(n,3).*

*The classes are n mod 12.*

**Density δ₃: every slot is 0, and the limit exists.** m\*₃ = O(n² log n) (§7, given J0a′, which is proved for stand-alone blocks at k = 3), so δ₃ = O(log n/n) → 0 along all n. Even prime powers carry only n²/κ₃ outside n ∈ {3, 4, 5, 8, 32}. So lim δ₃ = 0, and this family is sub-dense in the sense of `orbital-evasiveness-notes.md` §12.1.

**Exponent.** C(n,3) ~ n³/6.
- *Upper:* every slot is ≤ 2/3, given J0a′, and lim sup = 2/3, attained along the prime powers, where m\*₃ ~ n²/κ₃.
- *Lower:* S3 gives r·t/κ₃ ~ n^{1+θ} (§7's table), so a k = 2 rung θ gives exponent ≥ (1 + θ)/3. On the AL/AA split of `arithmetic-of-density.md` §3.6, that is lim inf ≥ 5/12 and ess lim inf ≥ 1.679/3 ≈ 0.560 unconditionally, and **= 2/3** under the θ = 1 endpoint ((BCG)-type supply). *§7 records that the supply analysis transfers "essentially intact"; no rung has been rerun at k = 3, so these lower values carry that caveat.*

**β₃ per class.**

| slot | value | standing |
|---|---|---|
| ess lim inf | ≥ the class ceiling of §5.7's realisable table (last column of the box), worst (2 − √3)/8 ≈ 0.0335 at class 11 | conditional on a k = 3 analogue of (BCG-AA), with κ_c and the mod-3 pins of that box; not formulated in the repo |
| ess lim sup | **unknown** | no k = 3 enumeration or certificate exists (§5.8), and the order bound gives only β₃ = O(log n) |
| lim sup | **∞ on class 8** | along n = 2^p, p a prime ≥ 5, the Galois gain grows with p (§2.2.3, proved for every such p; β₃ ≈ 4.84 already at n = 32). On other classes, whether prime powers p^q with growing q carry an unbounded gain is not checked |
| lim inf | ≥ the same class ceilings, worst (2 − √3)/8 ≈ 0.0335 at class 11 | conditional on the all-large-n form of a k = 3 (BCG-AA)-type hypothesis; not formulated in the repo |

So at k = 3 the per-class ess lim of β₃ is not known to exist even conditionally: the upper row is missing. This is the main asymmetry with k = 2. The exponent, by contrast, has ess lim 2/3 conditionally on both sides.

**Lean.** The exponent's lim sup ≥ 2/3 is the k = 3 case of `lean/KUniformLimits.lean`'s `expo_limsup_ge` (unconditional; = 2/3 needs J0a′). β₃'s lim sup = ∞ on class 8 is `lean/ThreeUniformLimsup.lean`'s `beta3_limsup_infinite`, unconditional: AΓL(1, 2^p) is built as an Oliver group, has ≥ p·n(n − 1) elements, and acts freely on 3-sets (`Mersenne.free`), so m\*₃(2^p) ≥ p·n(n − 1).
