# Chiral graph properties: the framework under A_n rather than S_n

*Companion to `enumeration-proof.md` and `arithmetic-of-density.md`. Those develop μ\*(n) for monotone **S_n**-invariant properties of E(K_n) — graph properties. This one ports the whole apparatus to monotone **A_n**-invariant properties, and works out what each construction costs when every group in it has to consist of even permutations.*

**Status.**

| section | standing |
|---|---|
| §1 the definition and why it is the right object | definitional |
| §2 the halving theorem | **proved**, one line |
| §3 the parity calculus | **proved**; each rule verified computationally, including the entangled-generator rule (F2) |
| §4 prime powers: KSS survives at 3 mod 4, at 2^a, and at four computed c ≡ 1 mod 4 | **proved** at primes; verified at every odd prime ≤ 31, at c = 4, 8, 16, and at c = 9, 25, 49, 81, 121, 169. **The proper-prime-power case ≡ 1 (mod 4) is settled within AΓL(1, c)** — Theorem 2′: rescued iff p ≡ 3 (mod 4); c = 25's exceptional groups sketched |
| §5 the chirality efficiency, and the ported cap formula | **derived**; the conclusion ε = 1 at every fused class is verified on the groups |
| §6 what is open | a to-do list; **n = 5 and n = 9 are now closed**, so the frontier is n = 13 |

---

## 1. The object

A **graph property** is a monotone family of subsets of E(K_n) invariant under S_n acting on the n vertices. A **chiral graph property** is the same with S_n replaced by **A_n**.

The difference is exactly a chirality. A chiral property may evaluate two *isomorphic* labelled graphs differently, provided every isomorphism between them is an odd permutation. That happens precisely for graphs G with **Aut(G) ≤ A_n**: their S_n-orbit splits into two A_n-orbits, and a chiral property is free to take one and leave the other. Graphs admitting an odd automorphism are unaffected, since their orbit does not split.

> **Two things follow immediately and are worth stating before any machinery.**
>
> - **Every graph property is a chiral graph property.** So evasiveness for all chiral properties is a *strictly stronger* statement than ARK: proving it is harder, and **finding a counterexample is easier**. That asymmetry is the reason to care — the chiral world is where a counterexample to something ARK-adjacent could plausibly live while ARK itself stays true.
> - **The prime-power theorem is not inherited, and has to be redone group by group.** KSS proves evasiveness at n = p^a using AGL(1, p^a), which is 2-homogeneous and Oliver. §4 shows that group is *not* inside A_n at odd p, so the argument has to be redone — and what replaces it is not AGL(1, c) minus a factor of two but, at some c, a *different* group of the same degree. It survives at every prime power except the powers of primes p ≡ 1 (mod 4) (Theorem 2′, with c = 25 modulo the sketch there).

Throughout, μ\*_chi(n) is the maximum over Oliver groups **Γ ≤ A_n** of the minimum Γ-orbital on pairs, and δ_chi = μ\*_chi(n)/C(n,2).

---

## 2. The halving theorem: nothing is lost by more than a factor of two

> **Theorem 1.** For every n, **μ\*_chi(n) ≥ μ\*(n)/2**, hence δ_chi ≥ δ/2.

*Proof.* Let Γ realise μ\*(n). The sign map Γ → {±1} is a homomorphism, so Γ⁺ := Γ ∩ A_n has index 1 or 2 in Γ. Γ⁺ is again an Oliver group — the chain conditions are inherited by subgroups with the same p and q, since Γ₂ ∩ Γ⁺ is a p-group, the middle quotient embeds in a cyclic group hence is cyclic, and the top quotient embeds in a q-group. Each Γ-orbital is a union of Γ⁺-orbitals, and the number of pieces is the index of the stabiliser's image, hence at most 2. So every Γ⁺-orbital has size at least half a Γ-orbital. ∎ *(Lean, `lean/Chiral.lean`: μ\*(n) ≤ 2·μ\*_chi(n) (`muStar_le_two_muChi`), with μ\*_chi the same supremum over Oliver groups inside A_n and the same `minOrb` as `Part0Mu.muStar`. No hypotheses.)*

**So the whole framework transfers with a constant, and Θ(n²) is untouched.** In particular the asymptotic constant 7 − 4√3 becomes at worst (7 − 4√3)/2 ≈ 0.0359, and §5 of `arithmetic-of-density.md`'s conjectural floor 1/25 becomes at worst **1/50**. Those are the worst cases the theorem allows; §5 finds that at odd n the factor is not paid at all.

> **When the factor is actually paid.** A Γ-orbital containing the pair {x, y} splits under Γ⁺ **iff every element of Γ stabilising {x, y} setwise is even**. If some odd element fixes the pair, the orbital survives whole. So the loss is not automatic, and §4 identifies exactly where it bites.

---

## 3. The parity calculus

Everything reduces to the sign of the three generator types the framework uses, on a block of size c = p^a. All three are elementary and all three are verified below.

> **(T) Translations.** x ↦ x + s on 𝔽_c is a product of c/p cycles of length p, so its sign is (−1)^{(p−1)c/p}. Hence **translations are even iff p is odd, or p = 2 and 4 | c.**
>
> **(M) The multiplicative twist.** x ↦ ux with u of order d fixes 0 and acts on 𝔽_c^× as (c−1)/d cycles of length d, so its sign is (−1)^{(d−1)(c−1)/d}. Hence **the twist is even iff d is odd, or (c−1)/d is even.**
>
> **(F) The block swap.** Two cases, and the framework needs the second.
>
>  **(F1) A pure diagonal F-cycle** on F blocks of size c is a product of c cycles of length F, sign (−1)^{(F−1)c}: **even iff F is odd, or c is even.**
>
>  **(F2) An entangled generator** — z:(i,x) ↦ (i+1, aᵢx) with ∏ aᵢ = A of order d, so that z^F is the full twist — has a different cycle type: one F-cycle on the F zeros, and (c−1)/d cycles of length F·d on the rest. So
>
>   **sgn(z) = (−1)^{F−1}·(−1)^{(Fd−1)(c−1)/d}**,
>
>  and at **full twist d = c − 1** this is (−1)^{F−1}·(−1)^{F(c−1)−1} = **+1 for every even F and every odd c**. Its F-th power, the diagonal twist across all F blocks, is the single-block twist's sign raised to the F-th, hence **even at every even F regardless of d**.
>
> **Gotcha, and it is the one this section is easiest to get wrong: (F1) is not the rule the framework needs.** A fused matching class is realised by *one* entangled generator, not by a block permutation and a twist separately (`arithmetic-of-density.md` §3.2.3), so its parity is (F2)'s and not the product of (F)'s and (M)'s. The two disagree exactly where it matters — see §5.

**A blanket consequence worth having first: any group of odd order is inside A_n**, since an element of odd order is a product of odd-length cycles. So every parity constraint below concerns 2-parts only — of the twist, of the block count, and of the characteristic.

*Verified.* (M) at every odd prime c ≤ 31 for d = c − 1 and d = (c−1)/2; (T) and (M) at c = 4, 8, 16 in characteristic 2. (F2)'s cycle-type formula against brute-force sign computation at c = 5, 7, 11, 13 and F = 2, 4; and the closed form at c = 5, 7, 9, 11, 13, 17, 25, 27, 29 with F = 2, 4, 6.

---

## 4. Prime powers: the theorem splits on c mod 4

This is where the qualification bites hardest, and it is worth doing in full because it is the case KSS settles unconditionally for graph properties.

**The full affine group is excluded at odd characteristic.** For c odd and d = c − 1, rule (M) gives sign (−1)^{(c−2)·1} = −1, since c − 2 is odd. So **AGL(1, c) ⊄ A_c for every odd prime power c** — confirmed by direct computation at c = 5, 7, 11, 13. The translations are fine; it is the full-order twist that is odd.

**So the largest admissible twist *inside AGL(1, c)* is d = (c−1)/2**, for which (c−1)/d = 2 is even and rule (M) gives an even permutation, for every odd c. What that twist buys depends on c mod 4, through whether −1 lies in the twist subgroup T of index 2. *(Read this as a statement about AGL(1, c) only. At a ≥ 2 the block also carries semilinear elements, and those can restore 2-transitivity inside A_c even when no linear subgroup does — see the box after Theorem 2, which is where the argument below stops being the whole story.)*

> - **c ≡ 3 (mod 4).** (c−1)/2 is odd, so −1 ∉ T, and ±T has order c − 1. The orbital is c(c−1)/2 = **C(c,2)** — the group is 2-homogeneous and the whole pair set is one orbital.
> - **c ≡ 1 (mod 4).** (c−1)/2 is even, so −1 ∈ T, and ±T = T of order (c−1)/2. The pair set splits into **two orbitals of C(c,2)/2 each**.

**Characteristic 2 loses nothing.** For c = 2^a with a ≥ 2, translations are even by (T) (4 | c), and the full twist of order c − 1 is odd-order hence even. So **AGL(1, 2^a) ≤ A_c** and is 2-transitive: one orbital, δ_chi = 1. Verified at c = 4, 8, 16, giving orbitals [6], [28], [120] = C(c,2) in each case.

> **Theorem 2 (the qualified prime-power theorem).** For n a prime power,
>
> **δ_chi(n) = 1** if n = 2^a with a ≥ 2, or n = p^a ≡ 3 (mod 4);
> **δ_chi(n) = 1/2** if n = p ≡ 1 (mod 4) is **prime**;
> and at n = p^a ≡ 1 (mod 4) with **a ≥ 2** the answer is not decided by AGL(1, n): computed, **δ_chi = 1 at n = 9, 49, 81, 121** and **δ_chi = 1/2 at n = 25, 169**.
>
> Consequently every nontrivial monotone chiral property is evasive at prime powers **n ≡ 3 (mod 4)**, at **n = 2^a**, and at **n = 9, 49, 81, 121**, by the KSS argument verbatim; at n a prime ≡ 1 (mod 4) that argument gives only two orbitals and no contradiction.
>
> *The prime case is proved*, since a solvable transitive group of prime degree p lies in AGL(1, p), whose only 2-transitive subgroup is the whole group — which §4's computation puts outside A_p. *At a ≥ 2 there is no such confinement*, and the box below exhibits what fills the gap.
>
> *Verified:* orbitals [21], [55], [171], [253], [465] at c = 7, 11, 19, 23, 31 (one orbital each), against [5,5], [39,39], [68,68], [203,203] at c = 5, 13, 17, 29 (two halves each) — all inside AGL(1, c).

> **The AGL(1, c) argument is not the whole story at a ≥ 2, and n = 9 is the counterexample.** §4 above rules out the *linear* groups, and at prime degree that is everything. At a ≥ 2 the block also carries **semilinear** elements, and a subgroup of ΓL(1, c) not contained in ΓL(1, c)'s linear part can be 2-transitive, even, and Oliver all at once.
>
> Concretely at **c = 9**: take **Γ = 𝔽₉ ⋊ ⟨ζ², ζ·Frob⟩**, where ζ generates 𝔽₉^×. The stabiliser is **Q₈** — it acts regularly on the eight nonzero elements, and Frob is not in it, Q₈ having a unique involution — so Γ is **sharply 2-transitive of order 72**, the classical 3²:Q₈. Every generator is even: a translation is three 3-cycles; ζ² is two 4-cycles; and ζ·Frob squares to −1, so it too is two 4-cycles. And Γ is Oliver, with Γ₂ = 𝔽₉ (a 3-group), Γ₁ = 𝔽₉ ⋊ C₄ for any of Q₈'s three cyclic subgroups of order 4, and Γ/Γ₁ = C₂. *Verified directly: all generators even, |Γ| = 72, and a **single orbital of size 36 = C(9,2)**.* So **δ_chi(9) = 1** and n = 9 is settled by the KSS argument after all.
>
> **Searched over ΓL(1, c) at the small prime powers ≡ 1 (mod 4)** — every subgroup transitive on 𝔽_c^×, with all elements even and admitting an Oliver chain — the rescue exists at **c = 9, 49, 81, 121** and does **not** at **c = 25, 169**. The apparent pattern is **p ≡ 3 (mod 4) with a even**, which is exactly when a semilinear element of the right order is available with an even cycle type; at c = 25 the natural candidate ζ·Frob has order 8 acting in three 8-cycles and is odd. *(The search covers ΓL(1, c)-type stabilisers only. The exceptional solvable 2-transitive affine groups — point stabiliser outside ΓL(1, c) — at c = 9, 25, 49, 121 are not enumerated here (the c = 9 group above is not one of them: its Q₈ lies inside ΓL(1, 9)); a full answer wants them, and none of them is likely to carry an Oliver chain at c = 25.)*
>
> **The pattern is a theorem, by Zolotarev.** For odd p and an 𝔽_p-linear map A on 𝔽_p^a, the sign of A as a permutation of 𝔽_p^a is the Legendre symbol (det A / p) (Frobenius–Zolotarev). Two cases give everything here:
>
> - **ζ**: det = N(ζ), a generator of 𝔽_p^×, hence a non-residue. So multiplication by ζ is **odd**, which is rule (M) at d = c − 1 again.
> - **Frob**: it permutes a normal basis cyclically, so det = (−1)^{a−1}, and Frob has sign ((−1)^{a−1} / p). At a even this is (−1/p): **Frob is odd iff p ≡ 3 (mod 4)**.
>
> Now let c = p^a ≡ 1 (mod 4) with a ≥ 2. An element ζ^i·Frob^j of ΓL(1, c) has sign (−1)^i·sgn(Frob)^j.
>
> - **If Frob is even**, every even element has i even. It therefore preserves the squares of 𝔽_c^×, and **no even subgroup of ΓL(1, c) is transitive on 𝔽_c^×**.
> - **If Frob is odd**, take j the odd part of a. Then H = ⟨ζ², ζ·Frob^j⟩ is even, and ζ·Frob^j swaps squares and non-squares, so H is transitive. H/⟨ζ²⟩ is cyclic of 2-power order, so 𝔽_c ⋊ H is Oliver: Γ₂ = 𝔽_c, Γ₁ = 𝔽_c ⋊ ⟨ζ²⟩, top q = 2. (At c = 9 this is the 3²:Q₈ above.)
>
> > **Theorem 2′.** For c = p^a ≡ 1 (mod 4) with a ≥ 2, A_c ∩ AΓL(1, c) contains a 2-transitive Oliver group **iff p ≡ 3 (mod 4)** (so a is even).
>
> This proves the pattern found by search, and extends it to every such c: rescued at 9, 49, 81, 121, 361, 529, 729, …; not rescued at 25, 125, 169, 289, 625, … *(The sign of Frob was also checked by cycle counting for p ≤ 29 and a ≤ 8.)*
>
> *The exceptional solvable 2-transitive groups* (Huppert) have degrees 3², 5², 7², 11², 23², 3⁴, so at p ≡ 1 (mod 4) only c = 25 has any. A 2-homogeneous group at c ≡ 1 (mod 4) is 2-transitive (Kantor), so these are the only other candidates. At 25 their point stabilisers are built on SL(2, 3), whose cyclic normal subgroups leave a quotient containing A₄, so — *sketch, not checked group by group* — none carries an Oliver chain. Granting that, **δ_chi(p^a) = 1/2 at every p^a with p ≡ 1 (mod 4), and δ_chi = 1 at every other prime power**. The lower bound 1/2 comes from the index-2 subgroup of AGL(1, c), which gives two halves.
>
> **So the residue class 1 mod 4 is the chiral world's hard case exactly when the characteristic is ≡ 1 (mod 4)** — primes and proper powers alike.

**Theorem 1's factor of two is realised, but on a thinner set than the residue class.** It is paid at every prime power p^a with p ≡ 1 (mod 4) — primes and proper powers alike (Theorem 2′); everywhere else the chiral and S_n answers agree at prime powers.

> **And it predicts where the interesting examples live — but n = 5 is settled, from another direction.** n = 5 is the smallest prime power where the factor is paid, and it is where the chiral analysis found a candidate: the down-closure of one A₅-orbit of Hamiltonian cycles is ℚ-acyclic with H̃₁ = ℤ/2, homotopy equivalent to the real projective plane ℝP² (see `pending-checks.md` R10).
>
> **That candidate cannot be completed, and the proof is already computed elsewhere.** A chiral graph property on 5 vertices is exactly a monotone property of the 10 pairs invariant under A₅ acting on pairs — which is **T(10,7)**, the first group at which `monotone-transitive-note.md` §3's criterion fails, and whose invariant monotone properties that note enumerates exhaustively: **3,176 of them, of which 112 have χ = 1 and 0 are non-evasive**. Since non-evasive ⇒ ℤ-acyclic ⇒ χ = 1, that is a complete search. **So every nontrivial monotone chiral graph property on 5 vertices is evasive**, ℝP² notwithstanding — ℚ-acyclicity with H̃₁ = ℤ/2 is not ℤ-acyclicity, and the exhaustive search is what confirms nothing else at n = 5 does better. The two notes reach this by different routes and should be read together: §4 here says *why the natural group falls short at n ≡ 1 (mod 4)*, and that note says *what happens at the resulting group*.
>
> **So the chiral frontier is n = 13**, the next prime ≡ 1 (mod 4). The remaining members are the primes **13, 17, 29** and the proper prime powers **25, 125, 169, 289, …** (every p^a with p ≡ 1 (mod 4), Theorem 2′) — **not n = 9**, which the box above settles, and **not n = 5**, which the search above settles. **The n where the natural group falls one orbital short are the chiral world's analogue of the non-prime-power n in the S_n world**, and for the same structural reason. (§5: this is where the analogy stops — unlike the non-prime-power case, the shortfall does not propagate into the composite analysis, because a *fused* class recovers the full twist.)

---

## 5. The chirality efficiency, and how the cap formula ports

Define, for a block of size c, the **chirality efficiency**

> **ε(c) = 1** if c = 2^a (a ≥ 2), or c = p^a with p ≡ 3 (mod 4);  **ε(c) = 1/2** if c = p^a with p ≡ 1 (mod 4) (Theorem 2′; c = 25 modulo the sketch there). *Caveat for c ≡ 1 (mod 4) with p ≡ 3 (mod 4):* the construction of Theorem 2′ puts a 2-element (ζ·Frob^j) in the **top** layer. Inside a configuration whose top prime q is odd, that construction is therefore unavailable, and whether another chain realises ε = 1 there is not checked — read ε = 1 at such c as conditional on q = 2 or on fusing the block,

so that the largest A_c-admissible intra-orbital on the block is ε(c)·C(c,2) rather than C(c,2). Then the framework ports as follows.

**The matching class — and ε = 1 whenever it is fused.** The cap d ≤ (c−1)/2 of §4 is a statement about a **single** block, where the twist must be even on its own. A *fused* class of even F does not need that: by (F2) the entangled generator is even at full twist for every even F and every odd c, and so is its F-th power, the diagonal twist. So

> **ε(c) = 1 at every even F, at every odd prime power c**, and the intra term is the full F·C(c,2) — the c ≡ 1 (mod 4) penalty applies only to **unfused** matching blocks (F = 1).

*Verified on the groups themselves:* ⟨translations, z⟩ on F·c points at c = 5, 13, 17 and F = 2, 4 has every generator even, and its pair-orbitals include the full F·C(c,2) — [20, 25] and [40, 50, 100] at c = 5, [156, 169] and [312, 338, 676] at c = 13, [272, 289] and [544, 578, 1156] at c = 17. Each of those c is ≡ 1 (mod 4), where a single block would be halved.

**The foreign block.** A foreign prime r has translations of odd order r, always even. Its twist is a q-power t, and by (M) it is even iff t is odd — automatic for **q odd** — or (r−1)/t is even. So:

> **an odd top prime q costs nothing**; at **q = 2** the twist is capped at half the 2-part of r − 1, i.e. **the efficiency η is halved on the Fermat branch and nowhere else.**

That is a sharp and slightly surprising localisation: the shifted-prime supply question of `aod` §3.6 is *unchanged* at odd q, and the whole ceiling analysis at η = 1 with odd q goes through verbatim.

**The block swap.** By (F1) a *pure* diagonal F-cycle needs F odd or c even, which at odd n would exclude every even fusion count. **That is not the constraint the framework faces**, because the swap is entangled: by (F2), at full twist and even F the generator is even at every odd c. So **even fusion counts are available at odd n, unconditionally**, and the F = F_mid·F_top split of `enumeration-proof.md` G.2 acquires no parity condition. In particular the **F = 4 shape that sets the ceiling at n ≡ 11 (mod 12) is not exposed here at all** — which disposes of the main worry in §6 item 1.

**The cap formula itself is unchanged.** cap_F(η) = η/(1 + √(Fη))² is an optimisation over sizes and is indifferent to which subgroup realises the terms; what changes is the *inputs*, each term acquiring its ε or halved η. So the ported ceiling is

> **cap_F(η; ε) = ε·η / (√ε + √(Fη))²**  — the same balance argument with the matching term scaled by ε,

reducing to cap_F(η) at ε = 1 (checked). **And ε = 1 at every row the odd ceilings use**, since those all take F ≥ 2 and a fused class pays no penalty. So the six mod-12 ceilings of `aod` §3.3.5 survive **unscaled** at odd n, not merely in form:

> **δ_chi(n) = δ(n) at every odd n, as far as the ceiling analysis sees.** The halving of Theorem 1 is a bound, and outside the prime powers ≡ 1 (mod 4) it is not paid. The remaining exposures are two, both narrow: an **unfused** matching block (F = 1, so the even classes' two-part S3 shape) pays ε = 1/2 at c = p^a with p ≡ 1 (mod 4), which is avoidable by choosing c ≡ 3 (mod 4) — a positive-density supply condition, not an obstruction, and one the rescued prime powers of §4 relax further; and the **q = 2 Fermat branch** halves η, which the odd ceilings do not use.
>
> So the global asymptotic constant stays at **7 − 4√3** rather than dropping, and the chiral floor conjecture is δ_chi ≥ 1/25 as in the S_n world, with 1/50 the weaker statement Theorem 1 *proves* unconditionally.
>
> **Where ε = 1/2 can still be paid, it costs less than a half.** ε enters both the numerator and the balance point, so a less efficient matching block is compensated by a larger share of n, and the cost is a factor **0.65–0.75** rather than 0.5. That applies only to the **F = 1** rows — the even classes' two-part shape — and only at c = p^a with p ≡ 1 (mod 4): 1/4 → 0.171573 (×0.686) at n ≡ 0, 4, 6, 10 (mod 12), and 0.133975 → 0.101021 (×0.754) at n ≡ 2, 8. Both are avoidable by taking c ≡ 3 (mod 4).
>
> **The F = 3 co-winner at n ≡ 2, 8 pays the same penalty, under the same condition** (added 2026-12-22; `pending-checks.md` A52). At these classes the ceiling (2 − √3)/2 is attained both by S3 at η = 1/3 (F = 1) and by S7 at F = 3, η = 1, n = 3c + r\*. Rule (F2) at F = 3, full twist and odd c gives an **odd** generator, so the "even F" exemption above does not cover it. Its even replacement z² rotates the blocks but carries only the square twist, so the fused class is whole at c ≡ 3 (mod 4) and halved at c ≡ 1 (mod 4).
>
> *No other element restores it at c = p^a, p ≡ 1 (mod 4)*, for any Oliver chain of the configuration:
> - A whole intra-block orbital needs the block-1 stabiliser to induce linear parts L with ±L = 𝔽_c^×. Since −1 is a square, that requires an element acting on block 1 by ζ^k with k odd.
> - The top quotient is a 3-group, because it carries the block rotation. So that 2-part must come from the cyclic layer H/P.
> - The foreign translations lie in H (r ≠ 3), and H/P is abelian. So the element's foreign part is a translation, hence even. S7 has no fixed points, and an odd permutation on fixed points would create an orbital of size 1.
> - Conjugation by the 3-cycle maps the element h to h^m, with m a unit mod c − 1 and so odd. Its exponents therefore satisfy (k₃, k₁, k₂) ≡ m(k₁, k₂, k₃). Mod 2 this forces k₁ ≡ k₂ ≡ k₃, all odd, so the sign (−1)^{k₁+k₂+k₃} is odd. *Checked exhaustively over all units m at c = 5, 13, 17, 29, 37, 41.*
>
> The argument uses sgn(ζ^k) = (−1)^k, which holds at prime c and, by Zolotarev, at every p^a with p ≡ 1 (mod 4). These are exactly the ε = ½ blocks. *Not covered:* c = p^a with p ≡ 3 (mod 4) and a even (9, 49, 81, …, where Frobenius is odd), and the edge case p = 3. These match the caveat in the definition of ε above.
>
> **The table is unchanged.** Penalised, the F = 3 row gives cap₃(1; ½) = 0.084041, below the penalised F = 1 row's 0.101021. So the class-2,8 ceiling under the penalty is still 0.101021, and both rows reach (2 − √3)/2 at c ≡ 3 (mod 4).
>
> **A coincidence worth noticing, and worth not over-reading.** cap₁(1; ½) = 3 − 2√2 and cap₂(1; ½) = 1/9 are **exactly S_n ceilings one rung down** — the ε = ½ penalty behaving like a shift along the existing ladder rather than a new constant, as one would expect if halving the twist acts like halving the efficiency. It is a numerical coincidence of the cap formula, not a structural correspondence: the two ladders are indexed differently and nothing transfers between them.

> **The governing modulus does not grow.** The S_n analysis keys on n mod 12 (`aod` §3.3.4). The chiral analysis would add a condition on **c mod 4** — and that condition applies only to unfused matching blocks and to the odd-F fused class at n ≡ 2, 8, so it never touches the odd classes, all of which fuse at even F. At the even classes it is a condition on the block, not on n, and c is free to be chosen ≡ 3 (mod 4). **So the chiral ceiling table is the S_n table, keyed mod 12, with a supply condition attached to the two F = 1 rows** and to the F = 3 co-winner at n ≡ 2, 8 (the odd-F box above).

---

## 6. Open


**Small-n values (`small-numbers.md`; `mu_small_settings.g`, `mu_products_lb.g`).**
- **μ\*_chi(n).** It is exact for n ≤ 10, over every Oliver subgroup class of A_n (`mu_small_settings.g`, and `mu_from_class_list.py` at n = 10). For 11 ≤ n ≤ 19 it comes from a restricted list (`mu_products_lb.g`), and it is exact wherever that list reaches μ\*(n), since μ\*_chi ≤ μ\*. Values:
  - 5 at n = 5, 6 at 6, 20 at 10, 18 at 12, 39 at 13, 42 at 14, 30 at 15, 68 at 17, 72 at 18;
  - C(n,2) at the other n ≤ 19.
- **So at n = 6, 10, 12, 14, 15 and 18 the chiral max–min equals the graph max–min**: the factor of Theorem 1 is paid only at primes ≡ 1 (mod 4) in this range.
- **M\*_OCR at n = 5 is 5** (exact, `ocr_small.py`; 26 OCR properties at e_max 5, 44 in all), equal to μ\*_chi(5).
- **Mismatched endpoints at n = 5.** There **is** a non-evasive chiral graph property on 5 vertices with f(∅) = 1 and f(K₅) = 0: 23 of the 40 A₅-classes, D = 9 (`nonevasive_search.py --chiral`, checked by `depth_verify.py`; `outputs/rv_chiral5_mismatched.txt`). By Adamaszek no S₅-invariant one exists. Read as a function on the 10 pairs, it is a Rivest–Vuillemin counterexample at degree 10 (`rv-mismatched-endpoints.md`).
  - **All of them.** There are exactly **254**, forming 127 mirror pairs with none mirror-invariant (the enumeration is complete; `outputs/rv_chiral5_all.txt`). Every one has D = 9 (`depth_verify.py`). Their 1-sets have between 232 and 792 labelled graphs.
  - **Why chirality is needed, and what every example does.** The C₅-invariant graphs are ∅, the two pentagons P and P′ (each the other's complement), and K₅. The Rivest–Vuillemin congruence for the Sylow 5-subgroup gives f(∅) − f(P) − f(P′) + f(K₅) ≡ 0 (mod 5), and since the sum is at most 2 in absolute value it is 0. So mismatched endpoints force **f(P) + f(P′) = 1**.
    - Under S₅, P ≅ P′ via x ↦ 2x, so f(P) = f(P′) and this is impossible. That is the counting argument of `orbital-evasiveness-notes.md` §7.14.
    - x ↦ 2x is a 4-cycle, hence odd, so under A₅ the two pentagons are the two hands of one chiral class. **All 254 examples take exactly one hand of the pentagon**: chirality is used there, and the obstruction disappears with it.
  - **A tidy subfamily.** 18 of the 254 are **anti-self-dual**: f(Ḡ) = 1 − f(G), which forces mismatched endpoints on its own and gives exactly 512 = 2⁹ labelled members. Every graph on 5 vertices pairs with its complement except the two self-complementary classes, the pentagon and the bull, and both are chiral with complementation swapping the hands. That is exactly what anti-self-duality needs.
    - In 4 of the 18 (two mirror pairs), **f = 1 on every disconnected graph**. Since the complement of a disconnected graph is connected, f there is "G is disconnected", except on pairs where G and Ḡ are both connected. On those pairs f picks one member: one hand each of the pentagon, the bull and P₅, and one class from each of two complementary pairs of 5-edge and 4/6-edge classes.
    - "Disconnected" alone is monotone and evasive. The choice on the both-connected pairs is what makes these non-evasive.
  - **Does this generalise?** The same mechanism is available at every prime p ≡ 1 (mod 4). There multiplication by a non-residue is odd (Zolotarev), so A_p splits the circulant classes into hands, and the C_p congruence that forces matched endpoints for graph properties at p = 5 can be met chirally. No example beyond n = 5 is known: n = 13 is far out of exhaustive reach.
- **At n = 6 the rungs above OCR** are M\*_𝔽₂ = M\*_ℚ = 6 and M\*_ℤ = M\*_contractible = 10 (`orbital-evasiveness-notes.md` §7.9).

1. **Recompute the ceiling table with ε — largely resolved in §5, in the favourable direction.** Every odd row fuses, so ε = 1 there and the six mod-12 ceilings carry over unscaled; the F = 4 shape is available at odd n after all, rule (F1) not being the applicable rule. What remains is narrow: confirm the two **F = 1** rows (even n) against the supply of c ≡ 3 (mod 4) blocks near their balance point, which is a Bateman–Horn question of the same kind as §3.6's and not a new obstruction.
2. **Redo the framework's bounded-cofactor Goldbach hypothesis (BCG) with the parity conditions.** Less is needed than it appeared. At odd n — every fused row — **no parity condition on c is added at all**, so the hypothesis's clauses transfer verbatim, in either quantifier strength. Only the even, unfused rows want **c ≡ 3 (mod 4)**, a positive-density condition thinning supply by a constant factor and landing in the same Bateman–Horn class. **Gotcha for anyone redoing this: do not impose c ≡ 3 (mod 4) globally.** It is unnecessary at every odd class, and imposing it there would halve the supply for nothing — the same error in miniature as requiring a congruence on c in the S_n analysis (`aod` §3.5.3).
3. **Verify the halving theorem is tight, and §5's claim that it is rarely paid.** Theorem 1 gives δ_chi ≥ δ/2 and Theorem 2 realises the factor exactly at prime powers ≡ 1 (mod 4); §5 argues it is paid **nowhere else** among the ceiling-setting configurations. A chiral analogue of `mu_enumerate_v3.py` — the same enumeration with a sign check per generator, using (F2) rather than (F1) for fused classes — would test that over the computed range, and the prediction is sharp: **δ_chi(n) = δ(n) at every odd non-prime-power n**. **The cheapest substantial item here**, since the enumerator already carries the layer data the parity rules need.
4. **The chiral floor conjecture.** δ ≥ 1/25 becomes δ_chi ≥ 1/50 by Theorem 1, but §5 suggests the truth is δ_chi ≥ 1/25 unchanged; the ladder of `ladder_verify.py` would need the same sign check per family to confirm it, and by (F2) the fused rungs should pass unaltered. *One thing transfers for free: the collapse theorem of `enumeration-proof.md` Part E‴ is a statement about SAFE scores, which do not see parity, and μ\*_chi ≤ B_safe holds since subgroups of A_n are Oliver groups. So wherever a chiral construction attains B_safe(n) — and above 1/25, B_safe(n) = μ\*(n) by Corollary E.6 — μ\*_chi(n) = μ\*(n) and the halving of Theorem 1 is not paid at all. Clearing 1/25 is not by itself enough: the chiral value must reach B_safe, not merely the line. The only place the two can differ above the line is where the chiral constructions fall short of B_safe, i.e. an unfused block with p ≡ 1 (mod 4) at even n (§5), which is a supply question rather than a structural one.*
5. **R10** (`pending-checks.md`) is answered — no chiral half of the Hamiltonian-cycle complex is ℤ-acyclic at any n ≡ 1 (mod 4) — and **n = 9 is closed twice over**: §4's box gives a 2-transitive Oliver group inside A₉, so every nontrivial monotone chiral property there is evasive. **n = 5 is now closed as well, and completely**: chiral properties there are the monotone A₅-invariant families on the 10 pairs, and `monotone-transitive-note.md` §6 enumerates all 3,176 of them with **none non-evasive**, which subsumes R10's Hamiltonian-cycle case and every other candidate at that n. **n = 6 is closed too** (`orbital-evasiveness-notes.md` §7.9): all 7,894 OCR chiral properties enumerated, the 860 𝔽₂-acyclic ones all evasive by exact decision-tree depth, though 336 of them (168 mirror pairs) are contractible; 12 pairs are proved non-collapsible, and none of the others has been collapsed. Where a chiral candidate could still live is the n at which the factor of two is paid and no exhaustive search has been run: the primes **13, 17, 29** and c = **25**, **169**.
6. **The proper-prime-power case ≡ 1 (mod 4) — settled within AΓL(1, c) by Theorem 2′** (§4): the semilinear rescue exists iff p ≡ 3 (mod 4), by Zolotarev's lemma. What remains is the exceptional solvable 2-transitive groups at c = 25, the only p ≡ 1 (mod 4) degree that has any; §4 sketches why none is Oliver, and a group-by-group check in GAP would close it.

## 7. The results in limit language

*In the vocabulary of `orbital-evasiveness-notes.md` §§12.1–12.2. The statistic is δ_chi = μ\*_chi/C(n,2), and the classes are n mod 12. C_i is the S_n class ceiling.*

**A two-sided comparison, both halves unconditional.**
- **δ_chi ≥ δ/2** is Theorem 1.
- **δ_chi ≤ δ** holds because an Oliver subgroup of A_n is an Oliver subgroup of S_n, so μ\*_chi ≤ μ\*.

**Slots per class i.**

| slot | odd classes 1, 3, 5, 7, 9, 11 | even classes 0, 2, 4, 6, 8, 10 |
|---|---|---|
| ess lim sup | **≤ C_i**, unconditional (δ_chi ≤ δ and the S_n upper row) | ≤ C_i, unconditional |
| ess lim inf | **= C_i under (BCG-AA)** | **≥ C_i/2** under (BCG-AA) alone, by Theorem 1; **= C_i** under (BCG-AA) with the matching block taken ≡ 3 (mod 4) at the F = 1 rows (and at the F = 3 co-winner at 2, 8) |
| ess lim | **C_i** under (BCG-AA) | C_i under (BCG-AA) plus c ≡ 3 (mod 4) at the F = 1 rows and the F = 3 co-winner; not known under (BCG-AA) alone |
| lim inf | = C_i under (BCG-AL) | ≥ C_i/2 under (BCG-AL), by Theorem 1; = C_i under (BCG-AL) plus c ≡ 3 (mod 4) at the F = 1 rows and the F = 3 co-winner |
| lim sup | 1 at 1, 3, 7, 9, 11; **1/2 at 5** | 1 at 4, 8; 1/2 at 2, 6, 10; 1/3 at 0 |

**Why the odd classes need nothing extra.** Their ceiling rows all fuse at even F (F = 2, or F = 4 at class 11), where ε = 1 at every odd c by rule (F2). Their foreign twists use odd q, which costs nothing (§5). So (BCG-AA)'s configurations are already chiral at full value.

**Why the even classes do.** (BCG-AA) deliberately has no clause on c (`arithmetic-of-density.md` §3.5), and the F = 1 rows pay ε = 1/2 at c = p^a with p ≡ 1 (mod 4). The strengthening, c ≡ 3 (mod 4) at those rows, is a positive-density supply condition of the same kind (§5). Its derivation from (BH-SW) has not been written out.

**lim sup, and the one class where it differs from S_n.** Upper: δ_chi ≤ δ and `orbital-evasiveness-notes.md` §12.2's 1/F_i. Lower:
- **Class 5 is the exception.** Its prime powers are exactly the p^a with p ≡ 1 (mod 4): p^a ≡ 5 (mod 12) forces p^a ≡ 1 (mod 4), and an even power of a prime ≡ 3 (mod 4) is ≡ 1 (mod 12). All of them have δ_chi = 1/2 (Theorem 2 at primes; Theorem 2′ and Huppert's list at proper powers, with c = 25 a single n). The non-prime-powers in the class have δ ≤ max((Q − 1)/(n − 1), 1/4) ≤ 1/3, since n is odd and so F ≥ 3. So **lim sup = 1/2 at class 5**, against 1 for S_n.
- **Classes 3, 7, 11** contain the primes ≡ 3 (mod 4), with δ_chi = 1.
- **Classes 1 and 9** contain p^{2k} with p ≡ 3 (mod 4), for example 7^{2k} and 3^{2k}. These are rescued by Theorem 2′, so δ_chi = 1.
- **Classes 4 and 8:** AGL(1, 2^a) ≤ A_n, so δ_chi = 1.
- **Classes 2, 6, 10 and 0:** the fused families 2p, 2·3^a and 3·2^a are even:
  - F = 2 by (F2);
  - F = 3 at c = 2^a, since z has one 3-cycle and one cycle of length 3(c − 1), both odd lengths, and the translations are even.

  So these classes give the S_n values 1/2 and 1/3.

**Lean.** `lean/LimitFormsVariants.lean` has `Chiral.muChi_le_muStar`, `LimitForms.deltaChi_sandwich` (δ/2 ≤ δ_chi ≤ δ), and `LimitForms.chi_slots`: ess lim sup ≤ C_i, ess lim inf ≥ C_i/2 under (BCG-AA) and lim inf ≥ C_i/2 under (BCG-AL). `lean/ChiralLimsup.lean` has the lim sup row on classes 3, 4, 7, 8, 11 (`limsup_eq_one`, = 1, unconditional), from even 2-homogeneous Oliver groups: the square-multiplier subgroup of AGL(1, q) at q ≡ 3 (mod 4), and AGL(1, 2^a). `lean/ChiralFused.lean` has the fused classes 2, 6, 10: lim sup δ_chi = 1/2 (`limsup_eq_half`; lower half unconditional, upper half given `HypHuppert`). It uses the two-block group ⟨translations, γ⟩, whose entangled generator is even at odd c (a block swap and a (c − 1)-cycle, both odd). `lean/ChiralZero.lean` has class 0: lim sup δ_chi = 1/3 (`limsup_eq_third`), from the same group on three blocks of 𝔽_{2^a}. There γ is a block 3-cycle times an odd-order multiplier, so both are even. `lean/ChiralFrob.lean` has classes 1 and 9: lim sup δ_chi = 1 (`limsup_eq_one`, unconditional). It uses Theorem 2′'s construction at q = s², s ≡ 3 (mod 4), with the involution x ↦ x^s in place of Frob^j. Its sign is counted directly (s(s − 1)/2 transpositions), so Zolotarev is not needed. So lim sup is in Lean on every class but 5. `lean/ChiralOdd.lean` has the odd classes' equality: ess lim δ_chi = C_i under (BCG-AA), the upper half given `HypHuppert` (`ess_lim`), and lim inf ≥ C_i under (BCG-AL). The reason is the one above: Σ₀'s fused configurations are even (`G_even`). `lean/ChiralFive.lean` has class 5's lim sup 1/2: the lower half unconditionally (at primes p ≡ 1 mod 4 the square-multiplier group is even with every orbit ≥ C(p,2)/2), the upper half given `HypHuppert` and `HypKantorChi`, which states the Kantor–Huppert classification as δ_chi ≤ 1/2 at p^a with p ≡ 1 (mod 4). `lean/ChiralEven.lean` has the even classes' equality: ess lim δ_chi = C_i under (BCG-AA) strengthened by c ≡ 3 (mod 4) or c = 2^a at the F = 1 rows (the witness `W0chi`), the upper half given `HypHuppert`, and lim inf ≥ C_i under the strengthened (BCG-AL). The realisation cuts the block's multipliers to the squares. The strengthening itself is assumed, as on paper, where its derivation from (BH-SW) is not written. So every chiral slot of §7's table is now in Lean.

**Exponent slots** equal μ\*'s, since δ/2 ≤ δ_chi ≤ δ.
