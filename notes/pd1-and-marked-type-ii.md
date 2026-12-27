# The PD(1) law, the marked Type II method, and Bhargava's candidate count

*Standalone working note. It collects what we understand of three unrefereed 2026 papers, so that nobody has to rebuild it from scattered paragraphs:*
- *OpenAI, "The Poisson–Dirichlet law for prime predecessors" (family 011, 24 September 2026; "PD" below), and its companion "Weighted dilation graphs, smooth shifted primes and totient fibers" ("S");*
- *OpenAI, "Primitive roots for every admissible integer base" (family 029, 4 October 2026; "the Artin paper");*
- *M. Bhargava, "Every nonsquare integer not equal to −1 is a primitive root modulo a positive lower density of primes", Hexagon 2610.00228v1 (12 October 2026).*

*The table rows these papers support stay in `arithmetic-of-density.md` §3.6 (the conditional PD(1) row and the Bhargava row), with the facts needed to justify them. This note holds everything else: the structure of the proofs, what we have and have not read, the obstruction to (BCP), the rate the route gives, the shift question, reception and Lean status. Trackers: `pending-checks.md` A46 and A53.*

**Stance.** None of these papers is refereed, and the analytic core (PD Thm 3.1) has no Lean formalization. Everything here is a claim used only as a named conditional input.

---

## 1. What each paper claims

**PD, Theorem 1.1 (the Ford–Konyagin–Luca conjecture).** For p uniform among the primes up to x, the normalised logarithms of the prime factors of p − 1 converge to PD(1) in every finite joint distribution. So p − 1 factors like a random integer.
- *Notation:* the 1 in PD(1) is the Poisson–Dirichlet parameter. PD(1) is the law of the large prime factors of a random integer, and of the cycle lengths of a random permutation. It is neither the shift in p − 1 nor a θ.
- *Consequence used by us:* the largest part has Dickman's law, so for each fixed θ < 1 a proportion 1 − ρ(1/θ) of primes have P⁺(p − 1) > (p − 1)^θ. That is Baker–Harman's statement at every θ < 1.

**PD, Theorem 3.1 (the marked Type II estimate).** A one-sided bilinear estimate for sums Σ α_m β_n F(mn − 1)·𝒲(mn − 1), with α_m an arbitrary bounded coefficient, a bounded **band-invariant selector** F, and the **marking weight** 𝒲 (§2). This is the analytic engine. Everything else is deduction from it, plus classical inputs.

**PD, Theorem 6.1.** The transference step that turns marked estimates into the full joint law. It imports S's Thms 3.5 and 3.11 and Lemma 3.4 (graph transference), plus an ideal-family norm bound.

**S alone** gives only x^{1−o(1)} smooth shifted primes. So the positive proportions in Thm 1.1 come from PD's own extraction (§7), not from S.

**The Artin paper.**
- *Prop. 2.1:* ≫ x/log²x primes p in a prescribed class mod M, with p − 1 = crQ, Q > x^{0.9} prime, c ∈ {2, 4}. That is relative density only 1/log x.
- *Main result:* infinitely many primes with a as a primitive root, for every admissible a.
- *Its Type II input* is Lemma 10.2 and Prop. 10.3, taken from PD Thm 3.1 and §§3–5.

**Bhargava.** Positive lower density of Artin primes, given a zero-free half-plane Re s > 1 − 1/N for Dedekind zeta functions. Cureton–Thorner's N = 6000 makes it unconditional, apart from the cited Type II input.
- *What we use* is not the Artin theorem but its candidate count (33)–(34): ≫ A_a·(ε/log Y)·x/log x primes p ≡ u (mod M) with p − 1 = crQ, r ≤ x^ε, Q > x^{0.9} prime, and every odd prime factor of r above Y.
- This **removes the Artin paper's extra log**: positive relative density, at every fixed ε.

---

## 2. The marked Type II method

The definitions, as Bhargava restates them (his §3).

- **Bands.** Fix K and exponents 0.1 < a₁ < ⋯ < a_K < 0.2. Let P_i be the primes in [e^{L^{a_i}}, e^{2L^{a_i}}], with L = log x. Then V_i = Σ_{ℓ∈P_i} 1/ℓ = log 2 + o(1).
- **Marking weight.** 𝒲(h) = Π_i ω_i(h)·2^{1−ω_i(h)}/V_i, where ω_i(h) counts the primes of P_i dividing h. It **vanishes unless every band has a prime dividing h**, and 0 ≤ 𝒲 ≤ B_K.
- **Invariance.** The selector must satisfy F(ℓh) = F(h) for every band prime ℓ.
- **The statement (Bhargava's Prop. 3, "MR").** In the marked sum, the exact roughness indicator R_γ(m) = 1[P⁻(m) > x^γ] can be replaced by its expected density B_γ(m), at a cost of O(x·L^{−6}).
  - This holds uniformly over selectors, intervals and dyads in a fixed exponent window.
  - K must be large in terms of the fixed data (β, γ, the window), but not in terms of F.

**Why the marks are there.** They let a rough-number condition on one factor of d = mn be swapped for its density, while keeping control of d − 1's factorisation. Distribution in progressions alone cannot do that, because of the parity barrier. The bilinear input is what gets past it (compare `tensor-method-barrier-sketch.md`).

**What we checked of Thm 3.1's proof:**
- *Checked:* the Cauchy reduction, i.e. the squared-prime error, discarding shared labels via τ² ≤ τ₄, and the determinant equation.
- *Minor arcs:* an operator-moment bound that uses only |α| ≤ 1.
- *Major arcs* (denominators ≤ L^{A₀}): need only Siegel–Walfisz.
- *So Thm 3.1 is really a claim about any bounded α with no bias toward small moduli.* It is plausible: a random-model heuristic supports it, band-invariant selectors are constant on classes of about exp(L^{0.1}) members, and no adversarial counterexample is apparent.
- *Not checked:* PD §§4–5 (the memory identity and the moment bound).

---

## 3. PD's extraction and the full law

**§7 (extraction), read in full.** Checked against the exact hypotheses of Thms 3.1 and 6.1, and every use is consistent:
- scales, coefficient supports and bounds;
- the selector's invariance;
- quantifier order (K is chosen after h, γ and the truncation);
- the allocation identity j^ω(q₀/j)^{ω−s} = j^s q₀^{ω−s}.

Its error terms recompute. The mark removal is sound: b disjoint arrays, then b → ∞, then h → ∞.

**§8.** The factorial-measure part is careful and standard. The size-biased sampling part was not read.

**Not read:** all of PD §6 beyond Thm 6.1's statement and the paragraph after it, S apart from §6.5, and Appendix 9.

**Dependency chain of Thm 1.1:** PD Thm 1.1 ← PD Thms 3.1 and 6.1 ← S (Thms 3.5, 3.11, Lemma 3.4), plus classical inputs.

---

## 4. Bhargava's construction, step by step

Read in full, from the v1 PDF. Section numbers are his.

1. **Progression (§2).** Fix M, c ∈ {2, 4} and u with (u, M) = 1, so that a is a quadratic nonresidue for every p ≡ u (mod M). The index i_p(a) is then odd. For us the progression only selects a subset, which is harmless (§6 below).
2. **The cofactor family (§4).** r = s·r₀.
   - *s* is supported on the marked primes. Its weighted mass is J_P = Σ 𝒲(s)/s ≍_K 1, with tail Σ_{s>x^t} 𝒲(s)/s ≪ exp(−t·L^{1−a_K}).
   - *r₀* is squarefree, with r₀ ≤ R = x^{ε/2}, all prime factors in (Y, Z] with Z = x^{ε/8}, avoiding the bands, and Σ_{q|r₀} 1/q ≤ τ. Its reciprocal mass is **H₀ ≍_K εL/log Y** (Lemma 4).
   - This reciprocal mass of order L is what removes the Artin paper's extra log. The restriction by τ keeps the local sieve products within a factor e^{20τ} of a fixed cofactor's (§6, eq. (20)).
3. **The weight (§5).** w(d) = 1[d ≡ u (mod M)]·Ψ(d/x)·F_x(d − 1)·𝒲(d − 1), where the selector F_x(h) = 1[h/h_P = c·r₀·Q, r₀ ∈ ℛ_x, Q > x^{0.9} prime].
   - F_x is band-invariant because it sees only h/h_P. **That is what forces the band primes into the cofactor.**
   - Here d need not be prime; only Q is. So Bombieri–Vinogradov applies to Q directly (Lemma 5, level D = x^{1/2−κ/2}), and X₀ = Σ w(d) ≍ xJ/L.
4. **Lower sieve, then Buchstab subtraction (§7).** Sieve d to x^b with Brun's block sieve. Then subtract by least prime factor n ∈ (x^b, x^{1/2−κ}]. MR replaces the roughness of the cofactor m by its density, and the Buchstab identity ∫ D_t(1 − t) dt/t = D_b(1) − 1 makes the large terms cancel. Result: U_κ ≥ (3/4 + o(1))·S_M·X₀/L.
5. **Semiprimes near √x (§8).** A two-variable upper sieve bounds them by C₂κ·X₀/L, with C₂ independent of K. MR is used twice, once in each variable.
6. **Parameters (§9).** M, c, u, Ψ, then κ, b, τ, then K are all fixed before ε, Y, N. Then any ε < ε_a = min(κ, b)/10 gives **(33): #C(x; Y) ≥ A_a·(ε/log Y)·x/L**.
   - A_a is independent of ε, Y, N.
   - **The threshold for x may depend on ε and Y.**
7. **Artin step (§§10–11).** This is not needed by us.
   - Failures with an odd prime q | r are bounded by the smoothed explicit formula under QRH(N): about (C_a/(Y log Y))·x/L, plus a power saving if ε < 1/N.
   - Failures with q = Q force p | Π_{j≤4x^ε}(a^j − 1), and there are few such p.
   - So Y ≍ 1/ε is chosen only to pay for these failures, which gives 1/(N log N).

**Bhargava's own scope statements:**
- "no prime-pair lower bound for each fixed r is required". Positivity comes only after summing over the family.
- The paper does not claim an elementary proof of MR.
- His Lean development checks the deduction from explicitly stated versions of the cited theorems, which remain hypotheses. Matching them to the sources is "a separate source check".
- Acknowledgment: "GPT-6 was used to help write and formalize the arguments". Hexagon marks the text as mixed human and AI, with "Human understanding: some parts".

**Narrower dependency than PD(1).** The count needs MR, i.e. PD Thm 3.1 and §§3–5 via the Artin paper's Lemma 10.2 and Prop. 10.3. It does **not** need PD Thm 6.1 or S's transference theorems, the least-tested part.
- From its citation list (A53.1), the Artin paper cites S only for elementary sieve and rough-density lemmas, with proofs included, and the parity paper (*Prime Predecessors with an Even Number of Prime Factors*) only for Siegel–Walfisz-type and long-prime exponential-sum lemmas.
- The Artin paper's proofs were not read. Bhargava's main theorem also uses Cureton–Thorner; (33) does not.

---

## 5. Why the route stops short of (BCP)

The obstruction is structural.
- **The marks need room.** 𝒲(mn − 1) vanishes unless each of the K bands divides mn − 1. With mn − 1 = p − 1 = crQ and Q > x^{0.9}, the marks must divide the cofactor, so **the cofactor is at least about exp(K·L^{0.1})**. On the (BCP) set p − 1 = dQ with d ∈ {2, 4, 6, 12}, every marking weight is identically zero. PD's mark removal by averaging over disjoint arrays then has nothing to average.
- **Moving the marks to Q − 1** (proving Q = mn prime) fails the other way. The side condition "dQ + 1 prime" is not invariant under h ↦ ℓh for band primes ℓ, as the selector must be.
- **No fixed-cofactor statement.** Positivity needs the cofactor family's reciprocal mass ≍ εL/log Y. A lower bound for one fixed r would be Sophie Germain strength.
- **Wrong kind of constant.** A sieve lower bound with an unevaluated constant cannot give (BH-SW), which needs exact local densities (`bcp-to-floor.md` §6).
- *Scope:* this rules out the marked method as it stands. A variant with marks on an auxiliary form that bounded-cofactor primes do have, with a selector that stays invariant, is not excluded. Nothing in the cited papers attempts one.

---

## 6. The θ-ladder input: fitting Shparlinski's Theorem 2

Checked in A53.1; the details are in `aod` §3.6.
- Thm 2 uses its input set only through its cardinality (`shparlinski-constants.md` §3(a)).
- Its shift is r − 1, the same as Bhargava's p − 1.
- A fixed class mod M only selects a subset.
- With r ≤ x^ε, P(p − 1) ≥ Q ≥ x^{1−ε}/4 > p^α for every α < 1 − ε.
- The dyadic count at x/8 puts the primes in (x/8, x/4], so c₀ = 1/8.
- Q is prime, the safe direction of `shparlinski-constants.md` §4.1.

**So n^{1+α} holds for almost all n, at every fixed α < 1, on PD Thm 3.1 alone.** That is n^{2−ε} for every fixed ε.

---

## 7. The rate: how close to n² does the route get? (our analysis, not in any of the papers)

**The question.** "n^{2−ε} for every fixed ε" is the same as n^{2−o(1)}, with no rate. To get a rate, let ε = ε(x) → 0 and see what survives.

**Thm 2's answer is a minimum of two orbitals.**
- *Input side (foreign orbital, about r·P(r − 1)):* with Bhargava's count, r·Q ≳ n²/x^ε = n²·exp(−ε·log n).
- *Companion side (matching orbital, about n·p):* `shparlinski-constants.md` §5 already lets γ depend on x, up to γ < 1 − (k/2)·loglog x/log x. That is legitimate, since Balog–Sárközy is applied at a fixed x. So the companion side is n²/(log n)^{k/2}, with k ≈ 3 for an input of constant relative density and 4 for relative density 1/log x.

**How small ε can be in Bhargava's argument.** He never lets ε shrink with x: ε is fixed, and the x-threshold depends on it. Traced through the proof:
- *Lemma 4's mass* H₀ ≍ εL/log Y needs only εL ≫ log Y.
- *Y* can be a fixed constant for us, since Y ≍ 1/ε is for the Artin failures only.
- *MR's parameters* (β, γ, window, K) are chosen before ε, and MR is uniform over the selector.
- *Lemma 5 and the sieve* need ε < κ, b, which only gets easier.
- ***The marks bind.*** s must contain a prime from each band, so the cofactor is at least exp(Θ(K·L^{a_K})). Equivalently, the tail (11), exp(−(ε/2)·L^{1−a_K}), is o(1) only if εL ≫ L^{a_K}. **So ε ≳ L^{a_K−1}**, between L^{−0.9} and L^{−0.8}.

**Result (plausible, not proved).** At ε ≈ L^{a_K−1}·log L (the uniformity read below needs the extra log L):
- input side: n²·exp(−O((log n)^{a_K}));
- relative input density ε raises k to about 3 + (1 − a_K), so the companion side is n²/(log n)^{1.9–2}, which doesn't bind;
- net: **n²·exp(−O((log n)^{0.1+η})) for almost all n, any η > 0**, since the bands can sit just above 0.1.

This beats every n^{2−ε} but is not n²/polylog. The sieve's polylog loss is invisible at this scale, so the transfer is essentially lossless. With bounded cofactors the opposite holds: the input is already Ω(n²), so the sieve's polylog is the whole loss, and the sieve can't certify a linear companion at all (`shparlinski-constants.md` §3(b)).

**On a log scale.** Write the losses as L_n[α] = exp((log n)^α (log log n)^{1−α}), which runs from polylog (α = 0) to polynomial (α = 1). The usual quasi-polynomial range exp((log n)^c) with c > 1 is the mirror image, above polynomial.

| route | loss below n² |
|---|---|
| fixed ε (the table rows) | n^{o(1)}, no rate |
| PD(1) law with Lichtman's rate (arXiv:2611.28392: error O_{u,ε}(π(x)/(log x)^{1/2−ε}) at fixed u; uniformity in u near 1 not stated) | about L[1/2], exp((log n)^{1/2+o(1)}) |
| Bhargava's count, ε ≈ L^{a_K−1} | about L[0.1], exp((log n)^{0.1+η}) |
| bands at e^{L^a} for every a > 0, if Thm 3.1 allowed it | exp((log n)^{o(1)}) |
| Shparlinski's companion ceiling | about L[0], (log n)^{3/2–2} |
| (BCG), circle method | none: Ω(n²) |

**Uniformity, read step by step.** Each place in Bhargava's §§4–9 where ε enters, with what it needs as ε shrinks with x:
- *Lemma 4:* the Markov step removes at most (ε/8)/(ε/2) = 1/4 + o(1) of the mass, at every ε; Mertens gives H ≍ log Z/log Y uniformly once εL/8 ≫ log Y.
- *The marked tail, (9) and (11):* Σ_{s > x^{ε/2}} 𝒲(s)/s ≪ exp(−(ε/2)·L^{1−a_K}). This must beat what it is compared with.
- *The tail (15), against X₀/L ≍ xJ/L²:* it needs exp(−(ε/2)L^{1−a_K}) ≪ L^{−2}, and the step after (24) needs it against X₀·V(W) with V(W) ≍ L^{−0.24}. Both hold once **ε·L^{1−a_K} ≥ C·log L**. This is the binding condition, and it is the mark obstruction of §5 in quantitative form.
- *(16), J_{≤x^ε} ≥ J/2:* the same tail, so the same condition.
- *Lemma 5:* Bombieri–Vinogradov at level x^{1/2−κ/2} only needs ε < κ. The fixed-modulus prime number theorem is applied at prime scale ≥ x^{0.99}, uniformly in r ≤ x^ε, as the paper says.
- *§6:* the marked primes' reciprocal sum is o(1) independently of ε; the τ-restriction is independent of ε.
- *§§7–8:* b, τ, κ and K are fixed before ε. The marked-replacement errors O(x·L^{−5}) are small against ε·x/(L·log Y) once ε ≫ L^{−3}.
- *(33):* the paper states A_a independent of ε, Y, N. Y can stay a fixed constant for us.

So the argument appears to run with ε = ε(x) as small as C·L^{a_K−1}·log L, giving loss exp(−(log n)^{a_K+o(1)}), the same form as above. This is a careful read, not a re-proof: no o(1) was redone with explicit constants. **The source archive contains only the TeX** (`artin_positive_proportion.tex`), not the Lean development, so how the formal theorem quantifies ε could not be checked. The lower limit a_i > 0.1 comes from PD Thm 3.1 and has not been traced to its source.

---

## 8. The shift question: p − a₀ instead of p − 1

Not needed for the ladder, which uses only p − 1. The PD(1) argument appears to give the same law for p − a₀, for every fixed a₀ ≠ 0, **with no a₀-dependent correction**. The statistic only sees prime factors ≥ exp(L^{0.1}), and all of those are coprime to a fixed a₀. (The shift is written a₀ to avoid our c and r in n = Fc + r, and the paper's a, b, c.)

**Where the shift enters:**
- PD (3.10): the target becomes t = a₀(b − a), with a, b the paper's moduli.
- PD Lemma 7.2: the progression class is ℓy ≡ −a₀ (mod r).
- PD (7.21): the model probabilities are unchanged for p ∤ a₀.
- S §6.5: the determinant identity becomes mh′ − m′h = ka₀ instead of k. The converse needs (m, ka₀) = 1, which holds since m is W-rough.
- PD Theorem 6.1: its proof already handles a family of shifts kD and isolates the unit shift at the end. With shift a₀, the raw term has shift a₀.

*Read:* PD §3.1, §3.4 and §7 in full; Thm 6.1's statement and the paragraph after it; S §6.5. *Not read:* PD §§4–5 (where the shift should appear only as the scaled target), the rest of §6's proof, §8 (skimmed), and S §5.

**Verdict:** very likely, not verified. The paper states only p − 1; the generality would be a one-line remark after Thm 1.1 that the paper doesn't have. Bhargava also works only with p − 1, though his selector would take a shift easily, since the class u (mod M) is already free.

**The interesting extension** is a₀ growing with x, e.g. |a₀| ≤ L^A or x^δ. That strains the |k| ≪ L^{O(1)} bounds and the "band primes ∤ a₀" step.

There is no route to ask the producers: the repository has issues disabled for outsiders.

---

## 9. Reception, refereeing and Lean status

**Reception.** Neither OpenAI paper is refereed, and none of the following works referees them. Some of them disclose AI assistance in writing or checking.
- *Lichtman* (arXiv:2611.28392, binary Chowla) refines the determinant framework and claims a quantitative rate for the PD(1) law (§7).
- *Hughes* (arXiv:2612.15815) gives a self-contained proof of an analogous moment bound in the same framework, and cites Thm 3.1 directly.
- *Bhargava* uses Thm 3.1.

None engages with Thm 6.1 or S's transference theorems. So the half that has been built on (Thm 3.1) is also the half our ladder needs. The untested half is needed only for the full PD(1) law.

**How much Bhargava adds.** Given the disclosed AI involvement, his preprint is not evidence that its author checked or endorses the marked Type II method, which he cites rather than reproves. What it adds is the deduction from Thm 3.1 to the candidate count, checked in Lean from stated hypotheses. That is a modest update over the OpenAI result alone, not an independent confirmation of Thm 3.1.

**Lean.**
- *In this repository* (`NTBhargava`):
  - Bhargava's (33)–(34) are the named hypothesis `HypBhargava33`, stated as in his §9 for one fixed a, with the candidates in (x, 2x).
  - Our step from there to the window input is proved, in `bhargava_window`.
  - `row_bhargava_aa` gives AA-exp = 1 with Balog–Sárközy.
  - One layer further back (`NTMarked`): Bhargava's Proposition 3, MR, is the named hypothesis `HypMR`. It is stated with his definitions and quantifier order; Buchstab's function is given by its integral equation, since Mathlib lacks it. His §§4–9 are the named implication `HypBhargavaDeduction` (MR ⇒ (33)–(34)). `row_bhargava_mr` gives AA-exp = 1 from MR, the deduction and Balog–Sárközy.
  - Not formalised: PD Thm 3.1, the Artin paper's Lemma 10.2 and Prop. 10.3, his deduction of MR from them (§3), and his §§4–9.
- The official marker of an OpenAI formalization is a per-family page `lean/docs/<family>.md` in github.com/openai/math. There is still no `lean/docs/011.md` or `029.md` (last checked in A46), and `lean/formalization.yaml` lists nothing on prime factors of p − 1 or on shifted primes.
- The only related Lean file there, `TotientFibers/FiniteFiber.lean`, formalizes the elementary pigeonhole transfer, with the smooth-prime count as a hypothesis.
- *Why it's absent* (our inference; the repository gives no reasons): Mathlib v4.37 has Dirichlet's theorem, Wiener–Ikehara, Chebyshev and a basic Selberg sieve. It has no Siegel–Walfisz, Bombieri–Vinogradov, large sieve, Brun–Titchmarsh or Dickman function. OpenAI's own tree has substantial analytic infrastructure, so this is a cost they haven't yet paid, not a hard barrier.

**Outside checks found:**
- a numerical probe to 3·10⁷, which fits the first two PD(1) components but not yet components 3–8 at that range;
- a conditional count-to-supply reduction that explicitly does not verify the analytic theorem.

No strengthening and no refutation was found.

**Our own numerical sanity check of the law's statement** (primes up to 5·10⁶): the fraction with P⁺(p − 1) > (p − 1)^θ is 0.345, 0.180 and 0.070 at θ = 0.677, 0.8 and 0.9. The limits are 0.390, 0.223 and 0.105, approached from below as expected.

---

## 10. Open items

- Read the Artin paper's Type II section (Lemma 10.2, Prop. 10.3) to confirm the chain stops at PD Thm 3.1 and §§3–5. So far only its citation list is checked (A53.1).
- Bhargava's §§4–9 have been read for uniformity (§7): they appear to allow ε ≥ C·L^{a_K−1}·log L, with no o(1) re-proved explicitly. His Lean development is not in the source archive; check it if it is released.
- Trace PD Thm 3.1's lower limit a_i > 0.1, and whether fewer or lower bands are possible at a cost (§7).
- PD §§4–5 (memory identity, moment bound) and §6, the unread core.
- The shift question with a₀ growing with x (§8).
- Whether Prop. 2.1's control of v₂(p − 1) and of the class mod M matters for the ceiling analysis (A46.2).
- Watch github.com/openai/math for `lean/docs/011.md` and `029.md`, and the literature for verification (A46.1).
