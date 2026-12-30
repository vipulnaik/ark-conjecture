# The hardness of evasiveness: what the conjecture's known corners cost

*A philosophical companion, not a results document. Nothing here is a theorem of ours; the content is an argument about **where the difficulty of the evasiveness conjecture sits**, assembled from what its proved special cases actually depend on. It exists because that argument kept recurring in conversation and is the sort of thing that decides what to attempt, which makes it worth writing down even though — especially though — it proves nothing.*

**Status.** Commentary throughout. The four dependencies in §2 are matters of record; the inference in §3 is defeasible and says so; §5's question is open and, as far as we know, unasked.

---

## 1. The shape of the argument

The evasiveness conjecture — in the general monotone-transitive form, that every nontrivial monotone function invariant under a transitive group is evasive — trivially implies every special case of itself. So for any particular family one can ask: **what does the cheapest known proof of that family cost?** If the answer is repeatedly "a deep theorem, and a different one each time", that is evidence about the conjecture even in the absence of any implication running the other way.

This is not a difficulty *theorem*. It is the same kind of reasoning as "the only known proofs of X go through the classification, so a classification-free proof of X is not around the corner" — defeasible, occasionally overturned, and still the right thing to reason from when deciding what to attempt.

## 2. Four corners, four imports

| special case | proved by | imports |
|---|---|---|
| prime-power **coordinate** count | Rivest–Vuillemin | a Sylow subgroup is already transitive — mild |
| prime-power **vertex** count (graph properties) | Kahn–Saks–Sturtevant | **Oliver's fixed-point theorem**, i.e. Smith theory for p-group actions |
| "S lies in a proper coset", at **every** finite group | Shareshian–Woodroofe (2016), via Brown | **CFSG** — a fixed-point-free action on the relative coset poset for each possible minimal normal subgroup; Guralnick–Shareshian–Woodroofe's later rational-homology strengthening goes through **invariable generation of finite simple groups**, again CFSG |
| the asymptotic half of the graph case | this project | a **Goldbach-type hypothesis** (BCG-AL), unproved |

Four corners, four imports from four unrelated deep theories, and no two of them share a technique. That is the observation the rest of this document is about.

> **The second and third rows deserve care, because each is easy to state slightly wrong.** RV's prime power is the number of *variables*; for graph properties that is C(n,2) = n(n−1)/2, never a prime power for n ≥ 4, so RV says nothing about prime-power *vertex* count and KSS is genuinely new there (`orbital-evasiveness-notes.md` Appendix C). And CFSG is paying for **more** than evasiveness in row 3: Shareshian–Woodroofe prove non-contractibility, which is strictly stronger, and the weaker route suffices for evasiveness — see §4.

## 2a. A worked example: planarity, re-derived through the framework

> **Planarity is not a new result, and this section does not claim it.** Best, van Emde Boas and Lenstra proved planarity evasive in **1974**, and Chakrabarti, Khot and Shi (2001) generalised it: **every minor-closed property is evasive for all sufficiently large n**. What follows is a *re-derivation*, kept because it illustrates something the literature results do not: how the framework's different routes partition a single property's domain, and which of them does the work. *(`literature-findings.md` item 18 records the Chakrabarti–Khot–Shi result; this section has not been checked against it.)*

*Planarity is the natural test case — monotone, nontrivial, and sparse — and following it exposes both how afterthought-like the asymptotic route is and where the actual work happens.*

**The asymptotic route is close to trivial, which is the point.** A planar graph has at most **3n − 6** edges, and BBKN gives μ\*(n) = Ω(n log n) unconditionally, so 3n − 6 < μ\*(n) for all large n and evasiveness follows from sparseness alone. The property's own content — Kuratowski, minors, anything planarity-specific — is never used. It is a corollary of a bound on the *number of edges*.

**Our μ\* table makes "all large n" explicit rather than asymptotic.** The only non-prime-power n where the sparse criterion fails — μ\*(n) ≤ 3n − 6 — are

> **n ∈ {6, 10, 12, 15, 20, 30}**, the worst being n = 30 with μ\*(30) = 78 against 84.

Past 30 it is never close again, since μ\*(n) ≳ 0.046·C(n,2) is quadratic against 3n. Prime powers are covered separately by KSS, which settles *every* nontrivial monotone property there. So the whole question reduces to six values.

**Two of the six fall to an elementary criterion with no Oliver in it.** Rivest–Vuillemin: if |P⁻¹(1)| is odd, the function is evasive. The labelled planar counts (OEIS A066537) are **32,071 at n = 6** — odd, and independently recomputed here — and odd again at n = 15. At n = 10 and 12 the counts are even and the criterion is silent.

**The remaining four fall to the shape of the orbitals, not to their size** — which is the interesting part, and is Vipul's observation:

| n | Oliver group | orbitals | why no orbital is planar | χ |
|---|---|---|---|---|
| 10 | 2 × 5, entangled | 2K₅ (20), K₅,₅ (25) | K₅ is non-planar; K₅,₅ contains K₃,₃ | **0** |
| 12 | 6 × 2, Γ₂ = C₂⁶, Γ₁/Γ₂ = C₆ (block rotation) | 6, 12, 24, 24 | some are planar, but the alternating sum survives | **2** |
| 20 | 4 × 5, **entangled** (step multipliers with product 2, a generator of 𝔽₅ˣ) | 4K₅ (40), 50, 100 | 4K₅ is non-planar; the cross orbitals contain K₃,₃ | **0** |
| 30 | 6 × 5, **entangled** (⟨z⟩ = C₂₄ cyclic) | 6K₅ (60), 75, 150, 150 | 6K₅ non-planar; the antipodal 75 is three K₅,₅ and contains K₃,₃; the two 150s exceed 3n − 6 = 84 | **0** |

Each χ ≠ 1, so each is evasive. *All four chains were checked to be Oliver: the n = 30 case needs the **entangled generator** — a block rotation plus full twist from one element, giving ⟨z⟩ = C₂₄ — because taking rotation and multiplier separately makes Γ₁/Γ₂ = C₄ × C₆, which is not cyclic and not Oliver.* That is the framework's own construction doing work in a place it was not designed for. The n = 20 row needs it too: the 10 × 2 group (C₂¹⁰ swaps, C₁₀ rotation) has orbitals 10, 20, 40, 40, 40, 40 and gives χ = 1 exactly, so it says nothing. The entangled 4 × 5 group — the μ\*(20) = 40 optimum, Γ₁/Γ₂ = C₁₆ — gives χ = 0. *(Orbitals and χ for the n = 12 and n = 20 rows recomputed by direct orbit enumeration and planarity testing of every orbital union.)*

> **So the framework re-derives planarity's evasiveness at every n** — which Best, van Emde Boas and Lenstra had in 1974 — but the four routes are not four alternatives, and counting them as such flattens the only distinction that matters here.
>
> > **Exactly one establishes *eventual* evasiveness: sparseness against μ\*(n).** It is the sole statement of the form "for all large n", and it is BBKN's, refined by our table. Everything else patches a finite residue.
>
> **KSS at prime powers is not an alternative to it**, despite covering infinitely many n: the prime powers are a density-zero set, so KSS leaves cofinitely many n untouched and reduces the eventual problem not at all. **Parity and orbital shape are finite patches by construction** — parity is a coincidence of one counting sequence at one n, and orbital shape requires inspecting the actual subgraphs at that n, a hand computation with no uniform version. Neither could scale to all large n even in principle: nothing makes a fixed orbital shape recur, and nothing governs the parity of A066537.
>
> **And the patches are downstream of the eventual route, not independent of it.** BBKN's Ω(n log n) gives eventual evasiveness with no explicit threshold; what our μ\* table adds is turning that into *fails at exactly six n*, and only then is the residue small enough to enumerate by hand. Sharpening the asymptotic route is what made the finite arguments possible, so the honest count is **one route, plus mopping up**.
>
> **And n = 10 appears here for the same reason it appears everywhere else.** It is in the residue because μ\*(10) = 20 is small relative to 3n − 6 = 24 — no Oliver group of degree 10 has a large enough orbital — which is exactly why the small-degree CSP has been grinding on it. What settles it is not anything about 10 being hard, but that its two orbitals happen to be 2K₅ and K₅,₅ and that *neither* is planar, for Kuratowski reasons. **The margin is one graph wide:** at t = 2 with trivial top, χ = [A ∈ P] + [B ∈ P], so χ = 1 — and the criterion says nothing — exactly when *one* of the two holds the property. Another sparse property satisfied by 2K₅ but not K₅,₅, or the reverse, would leave n = 10 open again with the same group and the same μ\*(10) = 20.

## 3. What the coset family shows, and the refinement that makes it sharper

The coset property — S ⊆ G lies in a left coset of a proper subgroup, invariant under left translation (`monotone-transitive-note.md` §5a) — is an instance of the conjecture, so the conjecture implies it. The only known proof at **every** finite group is Shareshian–Woodroofe's, which rests on CFSG. Hence: *anyone claiming a classification-free proof of the general conjecture is claiming a classification-free proof of that special case, which nobody has.*

> **Which conjecture this constrains, since it is easy to over-read.** The coset property is a monotone property invariant under a transitive group, but it is **not a graph property**. So the CFSG constraint binds the *general* monotone-transitive conjecture, and says **nothing about ARK** itself, which concerns only graph properties under S_n acting on edges. ARK therefore has strictly more room than the general version: one group to handle rather than every group, and that group the most symmetric one available. If anything makes a short proof of ARK plausible, it is that extra symmetry — the sensitivity conjecture's two-page spectral proof is the precedent for a long-open Boolean-function question closing by a route that owed nothing to the combinatorics before it.

> **But the CFSG dependence is on uniformity, not on the property.** At any *specific* group, evasiveness follows from a finite Möbius computation: Brown's identity **P(G, −1) = −χ̃(Δ(C(G)))** makes χ̃ ≠ 0 sufficient, and χ̃ is computable from the subgroup lattice. At solvable G it follows from Hall's formula with no classification at all. At **A₅** we computed P(A₅,−1) = −1560, so χ̃ = 1560 ≠ 0, and evasiveness there needs nothing deep. What is *open* is whether χ̃ ≠ 0 at **every** finite group — Brown asked it, and Shareshian–Woodroofe settled the stronger non-contractibility question instead.
>
> **So the hardness concentrates in the quantifier**, which is the same place the conjecture's own hardness sits, and the same shape as CFSG itself: a uniform statement all of whose instances are individually checkable. That is a more precise claim than "evasiveness is CFSG-hard", and it is the version this document defends.

## 4. Why the implication does not run the other way

It is tempting to hope for **evasiveness ⟹ some hard group theory**, e.g. Feit–Thompson. Three obstacles, in increasing order of seriousness.

1. **Evasiveness is the weak end of the chain.** Every proof runs χ(Δ^Γ) ≢ 1 ⟹ not ℤ-acyclic ⟹ not contractible ⟹ not collapsible ⟹ evasive, and each arrow loses information. Evasive functions with collapsible complexes exist, so "evasive" carries almost no topological content by itself. Extracting group theory from it means running uphill.
2. **There is no construction technology.** An implication would need: *from a group with property X, build a nontrivial monotone invariant function with a shallow tree.* In the monotone weakly-symmetric setting no non-evasive example was known when this was written, so there was nothing to adapt. *Update:* Henriksson's construction (`henriksson-counterexample.md`) now supplies such technology, as two general, transitivity-preserving lifts (ℤ-acyclic to collapsible, collapsible to non-evasive), at an enormous cost in size. It does not reach graph properties, and it builds a function from a complex, not from a group with a given property, so the implication sought here is still not available. Illies's counterexample and the scorpion are both non-monotone.
3. **A specific dead end worth knowing.** The natural route — "a transitive group with no transitive Oliver subgroup yields a non-evasive property, so the conjecture forces the gap to be empty" — fails immediately, because the gap is **not** empty: A₅ on 10 points and T(12,162) are in it (`monotone-transitive-note.md` §3), and the conjecture is presumably true at both anyway.

*And a caution about self-reference.* Oliver's theorem hypothesises a solvability-flavoured chain, and the framework's own arithmetic leans on classification-derived facts such as "solvable 2-transitive ⟹ prime-power degree". Any conditional theorem would have to draw on group theory genuinely upstream of what evasiveness proofs already consume, or it would be circular rather than a difficulty bound. **That, not the construction, is where such an attempt would most likely fail** — and it is the first thing to check, not the last.

## 5. The one reduction that looks available

Not "evasiveness implies Feit–Thompson", but something checkable and of the same species:

> **Question.** Must a proof of the general monotone-transitive conjecture yield, as a special case, a **classification-free proof that χ̃(Δ(C(G))) ≠ 0 for every finite group** — i.e. a classification-free resolution of Brown's question?

If the answer is yes, that is a genuine relative-difficulty statement rather than an impression: the conjecture would be at least as hard as an open problem in group theory whose only known partial resolution goes through CFSG. It looks close to automatic, since the coset property is a legitimate instance — but "close to automatic" is exactly the sort of thing this project has been wrong about before, and the gap between *evasive* and *χ̃ ≠ 0* (item 1 of §4) is precisely where it could fail. **Working it out is a self-contained afternoon**, and it is the highest-value item in this document.

> **Answer (2026-10-17): no, not as a special case.** The conjecture's conclusion for the coset property is that Δ(C(G)) is *evasive*, and that is the weakest link of the chain χ̃ ≠ 0 ⟹ not contractible ⟹ not collapsible ⟹ evasive (§4, item 1). Evasiveness implies none of the others, so a proof of the conjecture yields neither Brown's χ̃ ≠ 0 nor even Shareshian–Woodroofe's non-contractibility. To get Brown's question out, one would also need the converse bridge **"χ̃(Δ(C(G))) = 0 ⟹ Δ(C(G)) non-evasive"**, a statement with no known support, which would be false for complexes in general. Since no group with χ̃ = 0 is known, it cannot be tested on an example either. **What does survive is §3's statement**: the conjecture implies *evasiveness of the coset complex at every finite group*, whose only known proof goes through Shareshian–Woodroofe and hence CFSG. That is a relative-difficulty statement against an *evasiveness* question, not against Brown's.

## 6. Where the analogy with P vs NP holds, and where it breaks

**Holds.** A single uniform conjecture; many instances; instances settled ad hoc; and "why this instance is hard" reinforcing "why the general question is hard" with no formal implication between them.

**Breaks, and the break is instructive.** P vs NP's difficulty is underwritten by *theorems about proof techniques* — relativization, natural proofs, algebrization — which say no argument of a given shape can succeed. **Evasiveness has no barrier results of any kind.** What it has instead is the opposite: a succession of techniques that each work on a slice and then stop. That is weaker evidence than a barrier, and it points the same way.

**The closer analogue is the CFSG-free-proof question itself**, where the evidence is entirely "nobody has found one and the known routes go through the same heavy door" — and where the door has occasionally been opened.

> **A programme this suggests, which is the useful output.** The realistic direction is the reverse of the exciting one: **hard group theory ⟹ evasiveness of specific natural families**, with Shareshian–Woodroofe as the working example and the coset complex as the template. Identify Δ_P as a complex whose homotopy type is already studied, then bring the classification to bear on its homology. That is what settled the coset family at every group where Oliver could only do the solvable ones, and it is the transferable move for `monotone-transitive-note.md` §6's orbit complexes — whose resistance may simply be that no comparable identification has been found for them.

---

## 7. Why the question may have faded, which bears on who works on it

*Recorded because it is a structural reason, not drift, and it affects which kinds of attention the problem gets.*

**The famous-sounding half was settled early.** The problem has two halves. The *Aanderaa–Rosenberg* part — that every nontrivial monotone graph property needs Ω(n²) queries — was proved by Rivest and Vuillemin in 1975 (n²/16), and the constant has climbed since (`literature-findings.md` 19b, 19c). What is open is *Karp's* part: that the answer is exactly C(n,2). To a complexity theorist that reads as "is the constant exactly 1?" — a polishing problem in appearance, however deep in fact — and a problem whose asymptotics are known tends to leave the complexity mainstream. The neighbouring questions took the attention: sensitivity and block sensitivity, certificate complexity, polynomial degree, and randomized and quantum query complexity, where the randomized analogue of this very conjecture is open with a much larger gap.

**And its fame, where it has any, points attention the wrong way.** What fame the problem kept in combinatorics comes largely from KSS — a beautiful proof of the prime-power case — and fame that comes from a partial result directs effort along that result's route. The Oliver route is the one this project has shown to be capped: μ\*(n) is a constant fraction of C(n,2) at every non-prime-power n. So attention, where it arrives, tends to extend the known door rather than find another, which is roughly what this project's own sustained attention produced — a thorough map of the route's limits, not a proof.

## Appendix. The nerve lemma step, spelled out

*Because §3's chain from "contained in a proper coset" to "the coset poset" is three separate moves, and the middle one is the only interesting one.*

**The complex.** Δ_P has vertex set G and faces the subsets lying in a single left coset of a proper subgroup. Its **maximal faces are exactly the maximal proper cosets** gM, M a maximal subgroup: any S in a proper coset is in a maximal one, and gM is itself a face.

**The cover.** Cover Δ_P by those maximal faces. Each gM is a **full simplex** on its |M| vertices, hence contractible. Any intersection of cosets is empty or a coset — for gM ∩ hK either empty or a coset of M ∩ K — and as a subcomplex it is again a full simplex, hence contractible.

**The nerve lemma** says: if a simplicial complex is covered by subcomplexes all of whose nonempty finite intersections are contractible, the complex is homotopy equivalent to the **nerve** of the cover — the complex with one vertex per cover member and a simplex for each subfamily with nonempty intersection. Here every hypothesis is met by the previous paragraph, so

> **Δ_P ≃ N**, the nerve of the maximal proper cosets.

**And the nerve is the coset poset.** Apply the same lemma to the order complex Δ(C(G)) of the coset poset, covered by the sub-posets of cosets contained in a fixed maximal coset gM. Each such sub-poset has a top element, so it is a **cone**, hence contractible; the intersection of two of them is the sub-poset below gM ∩ hK, again a cone or empty. The nerve of *this* cover is the same N — one vertex per maximal coset, a simplex per subfamily with nonempty intersection. So Δ(C(G)) ≃ N ≃ Δ_P.

*Verified numerically rather than taken on faith:* χ̃(Δ_P), χ̃(N) and χ̃(Δ(C(G))) computed independently agree at C₄ (1), C₆ (−2), S₃ (−8) and A₄ (−30).

> **Where "proper" enters, since it is easy to read as a bookkeeping adjustment.** It is not one; it is in the **definition** of both objects and is what makes either non-trivial. Allow H = G and: (i) G is a coset of itself, every subset lies in it, Δ_P becomes the **full simplex on |G| vertices** — contractible, and the property becomes true everywhere, so not a property at all; (ii) the coset poset acquires a **top element**, so its order complex is a cone — contractible. *Both computed.* Properness is exactly what makes the property nontrivial in the evasiveness sense (∅ ∈ P, G ∉ P) and the complex something other than a point. The Euler characteristic is then whatever it is; no adjustment is applied at the end.

**One convention worth stating, since it is where sign errors live.** χ̃ is the *reduced* Euler characteristic, counting the empty face: χ̃ = −1 + Σ over nonempty faces of (−1)^{|F|−1}. Brown's identity is **P(G, −1) = −χ̃(Δ(C(G)))**, so a contractible complex would give χ̃ = 0 and P(G,−1) = 0. That is why "χ̃ ≠ 0" and "not contractible" are the same requirement here, and why non-evasiveness — which forces collapsibility, hence contractibility — is excluded by either.
