# The general k-uniform case: the stabiliser decomposition is complete at k = 3

*Companion to `three-uniform-note.md`, which does k = 3 in detail. This one asks what changes at k ≥ 4, and the headline is that **nothing new appears**. The k = 2 → 3 step switched on a genuinely new mechanism (the Galois part); the 3 → k step switches on none, widens the range of two existing ones, and kills one escape outright. Nothing here is load-bearing for k = 2.*

**Status, section by section.**

| section | standing |
|---|---|
| §1 the completeness theorem | **proved as a bound, conditional on J0a′**; the AGL part of the bound checked in Lean (`KUniformPP.orbit_lower`). J0a′ (the semilinearity of the block group, for primitive blocks) is an assumption, not a consequence of Lemma B. **At k = 3 it is proved for odd p**; **and for p = 2**, the L-primitive case via the cited structure theorem for primitive solvable linear groups. All of this is against the stand-alone semilinear block; configurations cutting the twist, and k ≥ 4, are open. The product form κ_k = τθγ needs joint attainment of the three maxima, verified at k = 3, 4 and open at k ≥ 5 |
| §2 the three factors at general k | τ **derived and now verified at k = 4**; θ **derived and checked in Lean for prime blocks** (`KUniform.orbit_law`), in a form that departs from the naive one from k = 5 (verified both ways); γ's criterion **proved at k = 3, 4** — confirmed computationally at k = 4's first distinguishing case — with the exact k ≥ 5 escape conditions open |
| §3 the escape ledger | **derived** from §§1–2 plus Livingstone–Wagner |
| §4 the ceiling table is k-independent | **proved** for k ≥ 3, in the generic column |
| §5 what degrades with k | derived |
| §6 open | a to-do list |

---

## 1. Why there is nothing new to find: the stabiliser decomposition is complete

The whole k-specific content of the framework sits in one function — the minimum orbit of a block group on k-subsets of a block. Everything else (Parts A–G of `enumeration-proof.md`, the shape space, the allocation, the supply questions) is k-agnostic, as `three-uniform-note.md` §1 establishes and as nothing below disturbs.

So the question "are there new escapes at higher k" is the question "are there new sources of orbit-stabiliser at higher k". And that question has a clean negative answer, for a structural reason rather than a computational one.

> **Proposition 1 (completeness of the decomposition).** Let a block of size c = p^a carry the group Γ(d, m) = 𝔽_c ⋊ (C_d ⋊ C_m) with d | c − 1 and m | a. For every k ≥ 2, the setwise stabiliser in Γ(d, m) of a k-subset S has a filtration by the three layers of Γ(d, m), and there is no fourth source. Hence, writing τ_k, θ_k, γ_k for the largest contribution each layer can make (§2),
>
> **orb_k(c, d, m) ≥ min( c·d·m / (τ_k·θ_k·γ_k) , C(c,k) )**,
>
> **with equality — so κ_k = τ_k·θ_k·γ_k — exactly when some single k-set realises all three maxima at once.**

*(Lean, `lean/KUniformPP.lean`, for the split group without the Galois layer, at any finite field of characteristic p: every k-set stabiliser in {x ↦ ux + v : u ∈ W} has order at most τ_k·θ_k(d), with τ_k the p-part of k (`card_stab_le`). So every orbit is at least c·d/(τ_k·θ_k(d)), c the field size (`orbit_lower`). Since a Galois layer of order m can raise a stabiliser by at most m, this is the inequality above in the generic case γ_k = m. Joint attainment is not claimed. As a check, c = 16, k = 4, d = 15 gives 16·15/(4·3) = 20, the computed value in §2.1.)*

*Proof sketch.* **Assume the block's group lies in AΓL(1, c)** — see the box below, which is where the real content sits — namely AΓL(1, c) = 𝔽_c ⋊ (𝔽_c^× ⋊ Gal), and this is a chain of subgroups each normal in the next with the displayed quotients. A stabiliser of S therefore has a filtration by its intersections with the three layers, and its order is the product of the three layer contributions **for that S**. **k enters only through which subsets of a given layer can fix a k-set**, never through the layer structure itself, because the layers are a property of the group and not of the arity. ∎

> **What the proof gives and what the product formula additionally needs.** The filtration is per k-set: it bounds |Stab(S)| by τ_k·θ_k·γ_k for every S, hence bounds the orbit below. Reading κ_k as the *product* of the three separate maxima additionally asserts that one k-set attains all three simultaneously, which the filtration does not supply and which is **not automatic** — γ's own criterion is precisely the statement that in the rise case *no* minimal orbit (one attaining τθ) is Galois-stable, so the factors demonstrably interact. Where joint attainment holds the formula is exact; where it fails the true minimum is **larger** than the formula, so a scoring that assumes the product **under-credits** — the unsafe direction at k ≥ 3 (`three-uniform-note.md` §5.8's trap). *Joint attainment is verified at every case computed: all 104 triples at k = 3, and at k = 4 the c = 16 case where an 𝔽₄-line is simultaneously an additive 2-flat and ζ₃-stable, and the c = 32 case where τ and γ act together (§6 item 1).* At k ≥ 5 it is conjectural along with the escape conditions of §2.3.

> **The semilinearity assumption is J0a, and at k ≥ 3 it is load-bearing rather than cosmetic.** Lemma B of `enumeration-proof.md` does **not** put a block's stabiliser inside AΓL(1, c); it constrains which blocks and twists are admissible, and Part B's own 3^{1+2} ≤ GL(3, 7) exhibits an Oliver-admissible stabiliser outside ΓL(1, 7³) whose orbital beats orb(c, d) by a factor 9 at k = 2. `three-uniform-note.md` §9.3 separates the two questions explicitly, and they must not be conflated.
>
> **At k = 2 the distinction is harmless; at k ≥ 3 it is not.** There the SAFE score caps a matching class flatly at F·C(c,2), which bounds *any* point stabiliser whatever, so a non-semilinear block cannot make the upper bound false — and the lower bound is an explicit construction, which a richer stabiliser could only supplement. So μ\*(n) = B(n) is J0a-free at k = 2 in both directions (`enumeration-proof.md`'s J0a entry), and what survives there is a single theorem-side clause, E.3(i) — plus, below density 1/25 only, the possibility that μ\* sits strictly inside [B_refined, B_safe] on a proper-prime-power stripped block (`enumeration-proof.md` Part E‴'s trichotomy), which J0a′ would also close. *One piece of a k = 2 analogue is already written: `pending-checks.md` A29's eigenvalue-orbit bound gives t ≤ a for the coupled foreign twist with no semilinearity assumption.* No such cap exists at k ≥ 3: C(c, k) sits far above the truth, and the entire content of m\*_k = O(n² log n) is that |Γ_B| is small. The upper bound therefore genuinely requires that no Oliver block group outside AΓL(1, c) does better.
>
> **What is needed is weaker than J0a as usually stated.** Not "every Oliver block stabiliser is semilinear", which is false, but:
>
> > **(J0a′)** For every k, the block group of a **primitive** block (B1 of `enumeration-proof.md`: 𝔽_p^a ⋊ H with H ≤ GL(a, p) irreducible) that is Oliver-admissible and *not* semilinear has minimum k-orbit **no larger** than the best semilinear block group admissible in the same configuration. Equivalently, such blocks never win.
>
> The comparator matters. Oliver constraints can cut the semilinear twist, for example to a q-power, so "admissible in the same configuration" is the right reference. For a matching block whose cyclic layer carries all of C_{c−1} it is AΓL(1, c) itself.
>
> **Status.** At **k = 3, J0a′ is proved for every p against the stand-alone semilinear block**, below. It rests on two cited classifications: Huppert's theorem on solvable 2-transitive affine groups (odd p) and Suprunenko's structure of primitive solvable linear groups (p = 2). **Open:** configurations that cut the semilinear twist below its stand-alone value, where the margins below (as small as 4/3) need rechecking; and **k ≥ 4**. There, counting k-sets in a subspace is too weak (about c^{1+(k−1)/m} sets in an m-component decomposition), so an argument has to bound stabilisers instead.
>
> **Proof at k = 3.** H is solvable (Oliver groups are), irreducible, so O_p(H) = 1, and it has a cyclic normal K with H/K a q-group. Every bound is of one of two kinds:
>
> - **an invariant family**: a set of 3-sets mapped to itself by V ⋊ H, whose size bounds the least orbit;
> - **an order count**: min₃ ≤ c·|H|.
>
> The semilinear comparator at k = 3 is c(c − 1)·g/(τ₃θ₃γ₃) with θ₃ ≤ 3. That is at least c(c − 1)/3 for p ≥ 5 and p = 2, and equals c(c − 1)/6 at p = 3.
>
> *Odd p.* For p odd every affine map sends a 3-term progression {v, v + x, v + 2x} to another, so **min₃ ≤ c·|±H·x|/2 for any x ≠ 0**.
>
> - **p = 3:** progressions are affine lines, counted three times, so the lines form a family of exactly c(c − 1)/6, equal to the comparator.
> - **p ≥ 5, ±H intransitive on V ∖ {0}:** a ±H-orbit of size ≤ (c − 1)/2 gives min₃ ≤ c(c − 1)/4 < c(c − 1)/3.
> - **p ≥ 5, ±H transitive:** by **Huppert** (Huppert 1957; Huppert–Blackburn XII.7.3; the exceptional degrees as listed by Passman, *Pacific J. Math.* 26 (1968)), either ±H ≤ ΓL(1, c), so H is semilinear, or c ∈ {5², 7², 11², 23²} and ±H normalises a Q₈ ≤ GL(2, p). Those four sizes were enumerated (`scripts/j0a_c49_exceptional.py`): every subgroup of N(Q₈) at c = 25 and 49, and every subgroup containing Q₈ at c = 121 and 529, using min₃(H) ≤ min₃(HQ₈). Every ±-transitive case ties AΓL(1, c) exactly (200, 784, 4840, 93104). The one larger value, 300 at c = 25, comes from groups that are not Oliver-admissible. The degrees 3² and 3⁴ fall under p = 3.
>
> *p = 2.* Huppert's list has no characteristic-2 exceptions, so a non-semilinear H is intransitive, but progressions degenerate and the families have to be built differently. O₂(H) = 1, so K has odd order; enlarge it by a central C_q if needed, so that K ≠ 1. Let L = 𝔽₂[K], of order ℓ = 2^b.
>
> - **K irreducible:** H is semilinear.
> - **K not homogeneous** (m ≥ 2 components of size w = c^{1/m}, permuted by H): the 3-sets inside component cosets number m·c(w − 1)(w − 2)/6 ≤ c(c − 1)/3. At m = 2 this needs (w − 1)(w − 2) ≤ w² − 1; at m ≥ 3, m·w²/2 ≤ w^m − 1. The same count, over L, handles **H imprimitive over L**, monomial groups included. *This family works for odd p too.*
> - **K homogeneous, V = L^e with e ≥ 2, b even:** L contains a cube root ω, and the **equilateral triples** {v, v + x, v + ωx} form an invariant family of exactly c(c − 1)/3. H ≤ ΓL(e, L) preserves L-line cosets, and ω's class under the anharmonic S₃ and Gal(L) is {ω, ω²}, since 1 + ω = ω² in characteristic 2.
> - **b odd:** q = 2 cannot occur. The Sylow 2-subgroup T of C_H(K) = K × T is normal, so T = 1, and H/K acts on K through Gal(L), of odd order b. So q is odd. **e = 2:** an odd-order group irreducible on L² mod scalars is not absolutely irreducible, since q-groups have absolutely irreducible degrees that are powers of q, so it lies in ΓL(1, c). **H primitive over L, e ≥ 3:**
>   - *Structure* (Suprunenko, as summarised in arXiv:2204.13375 and arXiv:1612.05959): F(H) = E·U with U cyclic, C_H(F) ≤ F, and E extraspecial of order q^{1+2n}, since O_r(F) ≤ K for r ≠ q.
>   - *Fields:* with L′ = 𝔽₂[U], even degree sends us back to the equilateral case over L′. Odd degree forces q ≥ 7, and dim_{L′} V ≥ q^n.
>   - *Count:* |H| ≤ c^{1/q^n}·q^{n²+2n}·a, which is ≤ (c − 1)/3 already at the smallest case, a = 21 and q^n = 7: log₂ about 15.8 against 19. So min₃ ≤ c|H| is below the comparator.
>   - If F = U is abelian, H is semilinear (e′ = 1) or reducible.
>
> **A near-counterexample at p = 2, excluded by primitivity.** On V = 𝔽₂ ⊕ 𝔽_{2^{a−1}}, H = AΓL(1, 2^{a−1}) acting by (t, x) ↦ (t, α·σ(x) + β·t) is Oliver and not semilinear, and it beats AΓL(1, c) at c = 16 and 64 (`scripts/j0a_counterexample16.py`, `scripts/j0a_p2_family.py`):
>
> | c | this group | AΓL(1, c) |
> |---|---|---|
> | 16 | 112 | 80 |
> | 32 | 160 | 4960 |
> | 64 | 9920 | 1344 |
> | 128 | 2688 | 113792 |
>
> But H fixes t = 0, so the action is imprimitive: it is a **fused class of two 2^{a−1}-blocks** (B2), already credited by the census with the same value. Scoring it separately in `mu3_menu.py` changes no row to n = 2000.
>
> **Computational corroboration**, independent of the proof:
>
> - every 2-generated subgroup of GL(2, p), p = 3, 5, 7 (`scripts/j0a_gl2_search.py`);
> - every 2-generated subgroup of GL(3, 2), and the extraspecial, wreath and reducible families in GL(3, 7) (`scripts/j0a_a3_probe.py`);
> - C₄ ≀ C₂ ≤ GL(2, 5) (`scripts/j0a_wreath25.py`);
> - a sample of GL(4, 2) (`scripts/j0a_gl42_probe.py --irreducible`);
> - the Sylow 3-subgroup configurations of ΓL(2, 8) (`scripts/j0a_p2_c64.py`).
>
> In every case the non-semilinear Oliver-admissible groups lose, usually by a wide margin, even when larger than the semilinear group: their extra elements fix 3-sets on invariant subspaces or frames.

**That is the answer, modulo J0a′, and it is unaffected by the attainment caveat**, since the caveat concerns how the three factors combine and not whether a fourth exists. The k = 2 → 3 step was not the discovery of a new mechanism but the *switching on* of two factors that were inert at k = 2: τ became nontrivial in characteristic 3, and γ became nontrivial in characteristic 2. Both were already present in the decomposition. Beyond k = 3 the same three factors take a wider range of values, and no fourth term can appear, because AΓL(1, c) has exactly three layers.

> **The corollary worth stating for anyone extending the programme.** A k = 4 or general-k enumerator does not need a new census, a new escape analysis or a new shape space. It needs the same enumerator with `orb` replaced by `orb_k`, and the entire k-dependence of the project is the three formulas of §2. That is a much smaller surface than the k = 2 → 3 step, which needed a new argument for γ.

---

## 2. The three factors at general k

### 2.1 τ: the translation factor, and the unification it produces

A k-set is fixed by a nontrivial translation exactly when it is a union of cosets of a nontrivial additive subgroup H ≤ 𝔽_c. Then |H| divides k and |H| = p^b for some b ≥ 1, so:

> **τ_k = p^{min(v_p(k), a)}** — the p-part of k, capped by the block's own exponent.

**This unifies two things the k = 2 and k = 3 documents state separately.** At k = 2 with p = 2 it gives τ = 2, which is exactly `orb`'s `char2` flag — the translation x ↦ x + 1 swapping a pair. At k = 3 with p = 3 it gives τ = 3, which is §2.2.1's affine-line failure, where the law "overstates by exactly the factor the additive lines cost". They are the same phenomenon with the same formula, and neither document could see that because each has only one instance of it.

Two consequences at higher k. The factor is no longer bounded by p: at **k = 4, p = 2** it is 4, so characteristic-2 blocks lose a factor of four, twice the k = 2 penalty — *verified: at c = 16, k = 4 the computed minimum under translations alone is exactly 4 = c/τ₄ (the orbit of an affine 2-flat), and at full twist it is 20 = 16·15/(4·3), both factors live at once*. And the *set of afflicted characteristics grows*: at arity k the primes that can bite are the p ≤ k, so the poison spreads as k grows, exactly as `three-uniform-note.md` §2.2.1 predicts in its aside.

### 2.2 θ: the twist factor — and the divisibility condition is on k *or* k − 1, not on k alone

A twist subgroup ⟨ζ′⟩ of order j acts **freely** on 𝔽_c^× and fixes 0. So a stabilised k-set S decomposes as full j-orbits plus possibly the fixed point: **j | k if 0 ∉ S, and j | k − 1 if 0 ∈ S**. Hence

> **θ_k = max{ j : j | d, and j | k or j | k − 1 }**.

*The j | k − 1 branch is not a technicality — it is already load-bearing at k = 3*, where the θ = 2 case is realised by {x, −x, 0}: an antipodal pair **plus the origin**, with 2 | k − 1 doing the work. The k = 3 documents caught that set in a parenthetical without isolating the mechanism.

**For k ≤ 4 this agrees with the naive "largest j ≤ k dividing d"**, because the divisors of k and k − 1 jointly cover {1, …, k} there. **From k = 5 they part company**, first at j = 3: a 5-set cannot be a union of 3-orbits (3 ∤ 5) nor 3-orbits plus 0 (3 ∤ 4), so an order-3 twist stabilises no 5-set at all. *Verified: at c = 13, k = 5 the computed minimum is 39 at both d = 3 and d = 6 — i.e. cd/1 and cd/2 — where the naive formula predicts 13 and 26. The corrected formula reproduces both.* *(Lean, `lean/KUniform.lean`, for a block of **prime** size c (ZMod c), **every** k with 1 ≤ k < c and any twist W ≤ 𝔽_c^× of order d: every k-set has orbit at least c·d/θ_k(d) under {x ↦ ux + v : u ∈ W} (`orbit_lower`) and some k-set has exactly that orbit (`orbit_attained`; together `orbit_law`), with θ_k as above. No hypotheses. Since an orbit never exceeds C(c,k), the min with C(c,k) is automatic: c·d/θ_k(d) ≤ C(c,k) always holds.)*

For a **foreign** block the twist t is a q-power (Lemma B′, which is k-independent), so:

> **θ_k(foreign) = the largest power of q dividing k or k − 1**.

At k = 2: 2 if q = 2, else 1. At k = 3: 3 if q = 3, 2 if q = 2, else 1 — matching `three-uniform-note.md`'s κ exactly. At k = 4: 4 if q = 2, 3 if q = 3, else 1. At k = 5 the corrected rule first shows: **4** if q = 2 (4 | k − 1), **5** if q = 5, and **1 if q = 3** — where the naive rule would say 3. The factor is bounded by k and is **1 for all q > k**, so for the large top primes the framework's best configurations actually use, θ is trivial at every arity.

### 2.3 γ: the Galois factor, and why its range widens without changing in kind

The k = 3 argument runs verbatim. A minimal Γ(d, 1)-orbit is stable under all of C_m exactly when some k-subset of the fixed field is available, and the fixed field of the full Galois group C_a is 𝔽_p. So:

> **γ_k = m always, except when no k-subset of 𝔽_c is Galois-stable — which requires p < k.**

Because 𝔽_p supplies a k-subset exactly when p ≥ k, and that is the whole content of `three-uniform-note.md`'s "the Galois part can help only when p < k". The escape clauses generalise with their size conditions attached: a proper Galois subgroup C_m with m < a has fixed field 𝔽_{p^{a/m}}, which supplies a k-set as soon as p^{a/m} ≥ k, so **the gain still requires m = a**; a twist prime j supplies a stable set exactly when j | k or j | k − 1 (§2.2), so the gain requires **gcd(d, k(k−1)) = 1**; and the subfield escapes through primes j | a apply where the subfield's orbit structure can assemble a k-set — the box below states what is closed and what is open.

> **Criterion (k = 3 and 4, where every clause is verified or verifiable).** The Galois part raises the minimum only if **p < k**, **m = a**, **gcd(d, L_k) = 1** and **gcd(a, L_k) = 1** with L_k = lcm(1..k); the gain is then the least prime divisor of a. At k = 3, L_3 = 6 and p < 3 means p = 2, recovering `three-uniform-note.md` §2.2.2 exactly. At k = 4 the criterion is confirmed computationally at its first distinguishing case (§6).
>
> **At k ≥ 5 the L_k conditions overreach, for the same reason θ_k needed correcting.** Each escape clause asserts a stable k-set *exists*, and existence is a size-and-divisibility fact, not a gcd with lcm(1..k):
>
> - **The twist clause.** A twist prime j supplies a stable k-set iff j | k or j | k − 1 (§2.2), so the correct necessary condition on the twist is **gcd(d, k(k−1)) = 1**, a strictly weaker demand than gcd(d, L_k) = 1 from k = 5 on (j = 3 divides L_5 but stabilises no 5-set).
> - **The subfield clauses.** A prime j | a supplies a stable set through the subfield 𝔽_{p^j} only if that subfield's Frobenius-orbit structure can assemble a k-set — which needs, at minimum, k ≡ α (mod j) for some 0 ≤ α ≤ p with enough room in the subfield. At k = 3, p = 2 both j = 2 and j = 3 clear this (the {0, ω, ω²} and 𝔽₈-orbit escapes); at larger k some j fail it, so **gcd(a, L_k) = 1 is sufficient-side only**, and the exact necessity condition at k ≥ 5 is open — the same delicacy §6 item 1 records for the freeness argument, now visible in the statement rather than only in the proof.
>
> So the honest general statement is: **gain requires p < k, m = a, gcd(d, k(k−1)) = 1, and the absence of every subfield escape** — with the last condition in closed form at k = 3, 4 and open beyond.

> **A gap in §§1–2: everything above is for the split group Γ(d, m) = 𝔽_c ⋊ (C_d ⋊ C_m).** ΓL(1, c) also has **non-split** subgroups H = ⟨ζ^e, ζ^i·Frob^j⟩ whose Galois part is coupled to a multiplier, and those contain no pure Frobenius. For them the Galois-layer stabiliser of a k-set is the set of elements ζ^u·Frob^v fixing it, which need not fix any subfield set. **So "the Galois part can help only when p < k" is false for non-split groups, already at k = 2:**
>
> - At c = 9, ⟨ζ², ζ·Frob⟩ (the 3²:Q₈ of `chiral-graph-properties.md`) has linear part C₄ but acts regularly on 𝔽₉^×. Its minimum pair-orbital is 36, double the split Γ(4, 2)'s 18.
> - At c = 343, ⟨ζ⁵⁷, ζ·Frob⟩ has linear part C₆ but minimum 3087 = 3·orb(343, 6) (`enumeration-proof.md` E‴).
>
> Both verified by orbit enumeration. Proposition 1's "no fourth source" survives, since the stabiliser still filters through three layers, but the γ formula and §2.3's criterion hold only for split block groups. The k ≥ 3 enumeration must also score non-split ones, or show they are dominated wherever the full split group Γ(c − 1, m) is admissible. They are dominated there, since a subgroup's minimum orbit never exceeds the whole group's. The question is live only where Oliver constraints cap the twist, such as a stripped twist, the chiral parity restriction, or a not-prime-power a.

**So the escape widens but does not change in kind.** At k = 3 only characteristic 2 can gain; at k = 4 and 5, characteristics 2 and 3; at general k, every p < k. It is the same escape, with the same coupling (§3), the same cost (the top prime is pinned to a divisor of a, and every foreign block then needs q | r − 1), and the same Oliver-constrained layer split. **A programme at k = 4 inherits `k3_galois.py` with L_3 replaced by L_4 and nothing else; a programme at k ≥ 5 must first replace the L_k tests with the size-aware ones above.**

> **The supply effect, restated at the corrected conditions.** The twist condition is a coprimality with k(k−1), so the density of admissible twists falls by ∏_{p | k(k−1)} (1 − 1/p) — a **mild, polynomially-driven thinning through the primes of k(k−1)**, not the superexponential collapse the L_k reading suggested. The escape survives at every k and reaches fewer blocks as k grows, but the thinning is gentler than lcm(1..k) arithmetic would give.

---

## 3. The escape ledger across k, and what the question was really asking

| escape | k = 2 | k = 3 | k ≥ 4 | new at higher k? |
|---|---|---|---|---|
| **shifted-prime / safe-prime** (the foreign block's twist) | yes | yes | yes | no — it is Lemma B′, which is k-independent |
| **Fermat / S5** (top-layer fusion, q = 2 forced) | yes | yes, larger prize | yes | no — and at every arity it is weakly dominated by cyclic-layer fusion at odd q, which keeps the full twist (`aod` §3.2.3) |
| **Galois** (semilinear twist) | **inert** (p ≥ k always) | new: p = 2 only | p < k, so more characteristics | **no — widened, not new** |
| **full density** (a block that is k-homogeneous) | **infinite family**: every prime power | **finite**: degrees 3, 4, 5, 8, 32 | **empty for k ≥ 5** | no — it *dies* |

**So the prediction that motivated this document is right, with one refinement worth having.** There is no new escape after k = 3, and the reason is Proposition 1: the Galois part was the last unused layer of AΓL(1, c), so once it is switched on there is nothing left to switch on. The refinement is that the traffic is not all one way — **the full-density escape disappears entirely at k ≥ 5**, by Livingstone–Wagner (for 5 ≤ k ≤ n/2 a k-homogeneous group is k-transitive, and solvable k-transitive groups have degree ≤ 4). At k = 4 it is already down to degenerate degrees. So:

> **Going from k = 2 to k = 3 trades an infinite escape family for a new finite mechanism. Going from k = 3 upward loses the rest of the first and keeps the second.** By k = 5 the only escapes left are the two that were already there at k = 2 — the shifted-prime and Fermat routes — and those are the ones that come from Lemma B′ and the layer structure rather than from the arity.

---

## 4. The ceiling table does not depend on k

This is the other reason there is little new to find, and it is a positive result rather than an absence.

By the degree count of `three-uniform-note.md` §4.1 — an intra term is F·orb_k ≈ s·c·m/κ_k, **quadratic** in n, while any cross term is a product of at least two part sizes, hence at least **cubic** — only intra terms bind at every k ≥ 3, and the margin widens with k. So the objective is the allocation problem alone, and by §5.2 there,

> **β_k := m\*_k / n² = 1 / (Σᵢ 1/√eᵢ)²**,  eᵢ = the part's value per unit size squared.

With a matching part of efficiency 1/(F·κ_c) and a foreign part of efficiency η_k/κ_r where η_k = t/(r − 1) = η/2 on the k = 2 convention:

> **β_k = 1 / (√(F·κ_c) + √(κ_r/η_k))²**,

which is the k = 3 formula with no k in it. **The arity enters only through κ_c and κ_r**, and in the generic column — matching twist not divisible by any j with 2 < j ≤ k, foreign twist with no q-power > 1 dividing k or k − 1 (q > k suffices), so κ_c = 2 and κ_r = 1 —

> **β_k = cap_F(η)/2 for every k ≥ 3**, exactly, by the one-line identity 1/(√(2F) + √(2/η))² = ½·η/(1 + √(Fη))².

So the generic column's *values* are the six mod-12 ceilings halved at every arity. **Whether a class can use the generic column is a separate question, and at k = 3 five classes cannot.** κ_c = 2 forces c ≡ 2 (mod 3), and this pins r mod 3 against the efficiency's own congruence. At n ≡ 0, 1, 6, 7, 11 (mod 12) the generic cell is then locally obstructed (`three-uniform-note.md`, the box after §5.7's table). At k = 3 the realised class ceilings therefore differ from cap_F(η)/2. Class 11's ceiling is (2 − √3)/8, from F = 2 at d = 12, not (7 − 4√3)/2 from F = 4. At general k the same mechanism runs through every prime j > 2 dividing k(k − 1), so which cells survive depends on k and has to be recomputed per arity. The parity constraint, the mod-8 supply mechanism and the η values are arity-free; the mod-3 (and mod-j) column rule is not.

> **What does move with k is which blocks are in the generic column.** With §2.2's corrected θ: κ_c = 2 needs no j > 2 with j | c − 1 and j | k(k−1), and κ_r = 1 needs no q-power > 1 dividing k or k − 1 — for which **q > k is sufficient** and, from k = 5, not necessary (q = 3 already has κ_r = 1 at k = 5). Both are congruence conditions through the primes of k(k−1), so the good class of **blocks** is keyed on a modulus that grows with k — polynomially, not like lcm(1..k). The generic column's *values* are k-independent, and so is the modulus keying that column — mod 12 at every arity (`aod` §3.3.4); the *realised* class ceilings are not, since (§4 above) which cells survive is decided mod the primes of k(k − 1) as well. What thins is the *set of blocks*, and hence of n, realising the generic column.

---

## 5. What actually degrades, and what the k-uniform statement is worth

Three quantities move with k, none of them a new mechanism.

**The density.** orb_k ≤ c(c−1)a/κ_k = O(c² log c) against C(c,k) ~ c^k/k!, so δ_k = O(log c / c^{k−2}) → 0 for every k ≥ 3, and faster as k grows. The right invariant is β_k, as at k = 3.

**The threshold, relative to the ambient.** m\*_k is **Ω(n²) and O(n² log n)** at every k — the numerator of the orbit bound never grows with k, because it is |Γ| for a block group inside AΓL(1, c), of order at most c² log c. *(Not Θ(n²): the Galois factor contributes m ≤ a = log_p c, and the gain of §2.3 is the least prime divisor of a, which is unbounded — §6 item 1's c = 32 case realises a gain of 5. The lower bound is what the evasiveness statement uses and is clean; the upper bound carries the log.)* So the statement

> *any nontrivial monotone k-uniform property all of whose members have fewer than m\*_k(n) = Ω(n²) edges is fully evasive*

holds at every k with the **same** order, while C(n,k) grows like n^k. As a fraction of the ambient the result decays like n^{2−k}. It is still the same service BBKN's Ω(n log n) performs at k = 2 — ruling out every sparse property — but "sparse" means an ever smaller share of the ambient as k grows.

**The penalties.** τ_k and θ_k are each at most k, so against the Galois-free count c·d a block loses at most a factor τθ ≤ k² to stabilisers (γ_k is at most m, which is not bounded in k, but it only cancels the Galois layer's own factor m); and the afflicted set of characteristics (p ≤ k for τ, p < k for γ, q ≤ k for θ) grows.

> **What does not degrade is the arithmetic.** The shifted-prime condition is Lemma B′'s and is k-independent; the Bateman–Horn systems are unchanged; the θ = 1 endpoint is still what Ω(n²) needs at general n. So `aod` §§3.5–3.6 transfer to every arity verbatim, which is the sharpest form of `three-uniform-note.md` §9 item 4: the arithmetic difficulty is not the price of chasing constant density, and raising k does not buy relief from it at any arity.

---

## 6. Open

1. **The γ criterion at k = 4 — verified computationally** at its first distinguishing case, **k = 4, c = 32, d = 31, m = 5.** Computed minimum **1240** with the Galois part against **248** without — ratio exactly 5 = lpf(a), both matching c·d·m/κ₄ with κ₄ = τ·θ·γ = 4·1·1 on the nose, and the full orbit partitions consistent (5 × 248 + 35 × 992 and 1240 + 7 × 4960, each summing to C(32,4) = 35,960). So the criterion stands at k = 4, τ and γ acting *simultaneously*. **What remains open is k ≥ 5's necessity direction**, where the analogue of §2.2.2's freeness argument meets the corrected θ: the counting "h|_S has order dividing a and the available orbit patterns" now runs over patterns constrained by k and k − 1 jointly, and no computation exercises it.
2. **τ_k on a case with v_p(k) ≥ 2 — confirmed at c = 16, k = 4** (§2.1): the factor is 4, both alone and jointly with θ = 3 at full twist.
3. **The k = 4 full-density question.** §3 asserts the escape is degenerate at k = 4 from the classification; the solvable 4-homogeneous groups of degree ≥ 6 should be read off Kantor directly rather than inferred, since Livingstone–Wagner's clean statement starts at k = 5.
4. **Prove joint attainment, or bound the gap.** Proposition 1 is a lower bound on orb_k; the product formula needs a k-set realising τ, θ and γ at once. Verified at k = 3, 4; at k ≥ 5 it wants either a construction (the natural candidate being a union of additive-subgroup cosets inside a Galois-stable subfield, chosen to have the right size mod the twist order) or an example where it fails, which would be the first genuinely new k ≥ 5 phenomenon and would matter, since the failure direction is the unsafe one.
5. **J0a′ beyond the stand-alone k = 3 case** (§1's box): in configurations that cut the semilinear twist, and at k ≥ 4. The k = 3 proof's invariant families (progressions, component cosets, equilateral triples) are 3-set families. Their k-set analogues are too numerous, so an argument at k ≥ 4 has to bound stabilisers.
6. **Whether any of this is worth writing up separately.** On the evidence here the honest answer is probably not: the content is "the k = 3 note, with three formulas generalised and one escape deleted", and it may belong as a closing section of `three-uniform-note.md` rather than as a document. The one result that stands on its own is **Proposition 1**, which is what makes the whole question answerable in closed form. *(A cautionary credit to the review process: the first draft's θ_k and L_k conditions were the natural guesses and both fail from k = 5 — caught because the k = 5 claims were computable at c = 13 for a few minutes' cost. Anything here still unverified at k ≥ 5 should be treated the same way before it is relied on.)*

## 7. The results in limit language

*In the vocabulary of `orbital-evasiveness-notes.md` §§12.1–12.2, for each fixed k ≥ 3. The statistics are δ_k = m\*_k/C(n,k), β_k = m\*_k/n², and the exponent log m\*_k/log C(n,k).*

- **Density δ_k: lim δ_k = 0.** m\*_k = O(n² log n) (§5) against C(n,k) ~ n^k/k!. *Conditional on J0a′*, which is proved only for stand-alone blocks at k = 3 (§1's box).
- **Exponent: lim sup = 2/k** on the same condition, along prime powers. **The lower slots are (1 + θ)/k** for the transferred k = 2 rungs, since S3's n^{1+θ} transfers by §5's "the arithmetic does not degrade": 5/(4k) and 1.679/k unconditionally, and **2/k** under the θ = 1 endpoint. The same caveat as at k = 3 applies: no rung has been rerun at higher k. So, conditionally, the exponent has ess lim **2/k**, the sub-dense regime of `orbital-evasiveness-notes.md` §12.1.
- **β_k per class:**
  - *ess lim inf* is at least the realised class ceiling, conditionally on a k-uniform (BCG-AA). The generic column's values are cap_F(η)/2 at every k (§4), but which cells survive the local obstructions depends on the primes dividing k(k − 1) and is worked out only at k = 3.
  - *ess lim sup* is **unknown**: there is no k-uniform enumeration, and only β_k = O(log n).
  - *lim sup is unbounded along n = 2^p* wherever the Galois factor acts (p < k, so characteristic 2 at every k ≥ 3), with gain lpf(a) = p (§5, and §6 item 1's c = 32 case at k = 4).
- **Full density** (k-homogeneous blocks) contributes only at finitely many n for k = 3, 4 and at none for k ≥ 5 (§3). So the lim sup of δ_k is 0 for k ≥ 5, not merely along density one.

**Lean.** `lean/KUniformLimits.lean` defines m\*_k(n) (`mK`) and proves the exponent's lim sup ≥ 2/k for every k ≥ 2, unconditionally, along n = 2^a (`expo_limsup_ge`): AGL(1, q) is Oliver (`chainH`) and k²·m\*_k(q) ≥ q(q − 1) (`mK_ge_field`). The upper half and lim δ_k = 0 need J0a′ and are not formalised.
