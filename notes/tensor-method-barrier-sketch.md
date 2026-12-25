# A parity-type barrier for spectral (tensor) arguments: a sketch

> **Disclaimer.** This is a stand-in written by non-experts, until people who work with arithmetic tensor geometry weigh in. It proves one trivial lemma rigorously. Applying the lemma to the actual December 2026 constructions rests on a **hypothesis about how those constructions use their arithmetic input**. Since 2026-12-22 that hypothesis is checked against the outline of OpenAI's ERH paper (§4a), not against its proofs. Do not cite this note as a barrier *theorem*.
>
> **Which constructions.** Two December families use tensor comparison:
> - OpenAI's *arithmetic tensor geometry* (ATG) papers: ERH, abc, Vojta, Schanuel, Mumford–Tate, Tate for divisors, Leopoldt, BSD (rank) and Tate–Shafarevich, among others.
> - The Alpöge–Claude–anonymous (ACU) proofs, announced 2026-12-07 and released as obfuscated Lean on 2026-12-12: ERH, abc, Vojta, Zilber–Pink, Artin holomorphy and others.
>
> Public commentary (O. Saha, X post, December 2026) reads ACU's key tool, tensor comparison, as strikingly close to ATG's first tensor theorem. That matches our own earlier analysis (session log 19). **Alpöge's November GRH proof is a different method** (a chain of theta lifts), so §§1–3 do not apply to it directly; only the general principle of §4a might.

*Context:*
- `literature-findings.md` §24 records the OpenAI and Alpöge results and their methods.
- §4a below records the 2026-12-22 check of the hypothesis against OpenAI's ERH paper.
- `parametric-hardy-littlewood.md` states the hypotheses we are blocked on: (PHL), with (BH-SW) and (BCG) as instances.

The question is whether the new methods can reach those hypotheses. This note argues that, **if** they take in the primes only through *linear* statistics, they cannot, for the same reason sieves cannot. §4a gives the sharper form the actual constructions suggest: they prove upper bounds on linear prime statistics, and they reach their theorems by contradicting a hypothetical excess in such a statistic.

---

## 1. Why spectral arguments admit clean barriers

Strassen's duality theorem says the asymptotic spectrum is **complete** for asymptotic restriction. If S^{⊗n} is not obtainable from T^{⊗(n+o(n))}, some spectral point witnesses it (monotone, multiplicative, additive on direct sums, normalised on unit tensors). So, inside the tensor world, the only limitation is which spectral points one can construct and evaluate.

Any limitation of an *application* therefore sits in the **encoding**, the step that turns arithmetic input into tensors. That gives a precise template for a barrier:

> If two different arithmetic inputs produce tensors that no spectral point can tell apart, then no spectral argument proves a statement that is true for one input and false for the other.

This is the shape of Selberg's parity barrier for sieves, transplanted.

## 2. The abstract setting

- **Input.** A nonnegative weight a: ℕ → ℝ≥0, intended to be the primes (a = Λ, or 1_P·log).
- **Statistics.** A class 𝓛 of *linear* functionals of a. The model case: sums of a over intervals [X, X + H] with H ≥ X^{1−δ}, restricted to residue classes a mod q with q ≤ Q. Logarithmic-measure unions of such intervals and fixed-prime digit conditions are included, since they are finite combinations of these.
- **Encoding.** For each scale n, a family of tensors T_n(a) built from a. The argument concludes something about a from inequalities φ(T_n(a)) ≥ φ(S_n), or ≤, for spectral points φ, together with the two-error robustness estimates.

**Hypothesis (L), locality of the encoding.** T_n(a) depends on a only through the values ℓ(a), ℓ ∈ 𝓛, and robustly so. If |ℓ(a) − ℓ(a′)| ≤ η_n for all ℓ ∈ 𝓛_n, then T_n(a) and T_n(a′) differ by an error of the kind the robustness theorem absorbs, with η_n set by the argument's precision.

## 3. The lemma (trivial, and rigorous given (L))

> **Lemma.** Assume (L). Let a, a′ be weights whose 𝓛-statistics agree to within the precision η_n at every scale. Then every conclusion that a spectral argument with that encoding draws about a, it also draws about a′.

*Proof.* Under (L) the tensors differ only by absorbed errors, so every spectral inequality used holds for both, and so does the conclusion. ∎

All the content is in exhibiting the pair a, a′.

## 4. The parity pair, and what it blocks

**The pair.** Let λ be the Liouville function, and let a′ be a parity-shifted companion of a: the classical Selberg-type construction, which moves the weight from numbers with Ω odd to numbers with Ω even while preserving 𝓛-statistics. (Friedlander–Iwaniec, *Opera de Cribro*, ch. 16, is the standard treatment; we do not re-derive it here.) Its 𝓛-statistics differ from a's by sums of λ over intervals in progressions. Those are small:
- at the polylogarithmic precision of Siegel–Walfisz, unconditionally;
- at **square-root precision**, by GRH for Dirichlet L-functions. That is now a theorem (Alpöge, November 2026, Lean-certified; `literature-findings.md` §24), since GRH is equivalent to square-root cancellation of λ, as of Λ, in progressions.

So, at least for long intervals and small moduli, **the proved GRH itself makes the parity pair indistinguishable at the precision these methods work at.** That is a pleasing irony, if the sketch is right.

**What is blocked.** Statements whose truth differs between a and a′:
- *Lower bounds for correlations* Σ a(n)·a(dn + 1), Σ a(m)·a(n − Fm), and the like. That covers twin primes, Sophie Germain pairs, binary Goldbach, and our (BH-SW), (BCG) and (PHL). The parity companion can be arranged to make such sums vanish, or to change them by a constant factor, while the linear statistics stay put. This is the sieve parity barrier, verbatim.

*Precision, as now known.* Square-root cancellation of λ in progressions also follows from OpenAI's ERH paper (its Corollary covers Hecke and Artin L-functions), Lean-formalized but unrefereed. So the parity pair is indistinguishable to linear statistics at square-root precision under either claimed proof.

**What is not blocked.**
- *Statements about the 𝓛-statistics themselves.* RH and GRH are of this kind: they are equivalent to square-root error in interval and progression sums of Λ. A fake model would have to change those statistics, so the lemma says nothing, which is consistent with the method having proved them.
- *Upper bounds* for correlations. Brun- and Selberg-type upper bounds are not parity-sensitive.
- *Statements about the arithmetic of ℤ that do not pass through a weight on primes.* The Vandermonde-and-Fermat step of the ERH proof, and abc, height and Diophantine statements generally, take no input of the form "a weight on the primes", so the lemma is silent on them.

This lines up with what both releases contain: zeros, heights, Diophantine finiteness, and squarefree and power-free statistics, with no prime-correlation lower bound anywhere.

## 4a. Checked against OpenAI's ERH paper (2026-12-22)

*Read:* the introduction and outline of *The extended Riemann hypothesis for Dedekind zeta functions* (11 December 2026), the two-error theorem of *Arithmetic tensor geometry*, and keyword scans of both and of the abc paper. The proofs were not read.

**How primes enter.** The model is Stepanov's method, as simplified by Bombieri for curves over finite fields. The auxiliary object is a Vandermonde-type integer n, built from integers in [0, H) with no reference to primes. For each p ≤ M, Fermat/Frobenius makes n divisible by p to high order, column by column. The product formula then gives

  Σ_p v_p(n)·log p ≤ log |n|,

an **upper bound** on a weighted count of primes. The tensor replaces the single determinant in order to raise the multiplicities without raising log |n| too much. Primes are *places* here, not an input weight: (L) in the form of §2 is not the right description of the encoding.

**How RH follows.** By contradiction. A zero off the critical line produces a union of intervals of logarithmic length at most log q on which Σ (log p)/p **exceeds** log q. The excess persists as the endpoints are rescaled. Digits at a fixed prime q are used to amplify it, until the upper bound is violated. So the prime-facing content of the method is: *no excess, in any union of intervals, of the linear statistic Σ (log p)/p.*

**The barrier in the form this suggests.** Replace (L) by:

> **Hypothesis (X), excess detection.** The method proves a statement S by showing that ¬S forces an excess, beyond the method's upper bound, in some linear statistic of the primes: sums of weighted prime counts over interval unions and progressions.

Under (X) the §3 lemma applies with the roles made concrete. If ¬S is consistent with every linear statistic being exactly as predicted, at the precision the method uses, there is no excess to detect. A **deficit** of twin primes, of Sophie Germain pairs, of (BH-SW) pairs, or of (BCG) representations is consistent with exact linear statistics, by the parity pair of §4. So (X)-type methods cannot prove the lower bounds we need. They do prove RH and GRH, because a zero off the line *does* force an excess. Upper bounds for correlations are unaffected either way.

The announced ACU mechanism for Artin holomorphy, as described in public commentary, has the same shape. A pole at height γ, fed through the explicit formula with test functions tuned to γ, forces certain Galois-indexed correlations of heights to exceed their expected value by about log², while the tensor-geometric bound allows only about log. These are correlations of arithmetic-geometric heights, not of primes, so the lemma says nothing about them.

**What the releases contain is consistent with this.** The clone at commit `25d68c0` (2026-12-19) was checked. No ATG manuscript claims a prime-correlation lower bound; the batch is Diophantine, height, transcendence and Galois statements, plus ERH and RH-type statements. The scans found no Type II or bilinear prime sums: "bilinear" refers to Strassen's bilinear complexity, "Bombieri" to Bombieri's proof of RH for curves, and "correlation" to cosines between tensors (ATG's "correlation with shared labels"). OpenAI's parity-breaking bilinear work is elsewhere, in the September papers: the marked Type II estimate, μ(p − 1) = 1, and two-point correlations of multiplicative functions. It is not tensor-geometric, and it stops short of bounded cofactors (`arithmetic-of-density.md` §3.6).

**Checked clean.** The two-error theorem is as §5.2 describes it. It is *Arithmetic tensor geometry*'s "planar spectral functionals and the two-error bound", with Y = Z + G + L, Z ∈ 2^{−b}ℤ, G ∈ 2^qℤ, a Euclidean error α and a 2-adic error β.

**Not checked.** The proofs beyond the outline; how the abc, BSD and Tate papers take in primes, beyond keyword scans; ACU's method, beyond public commentary and session log 19; whether any manuscript newer than the clone changes the inventory.

## 5. Where the sketch can fail

1. **(X) may be false for the actual constructions.** This is the crux. §4a confirms the shape for OpenAI's ERH paper at outline level: an upper bound on Σ(log p)/p over log-measure interval unions, amplified by digits at a fixed prime, contradicted by a hypothesised excess. Public descriptions of ACU's December proofs suggest the same shape. But we have read outlines, not proofs. If either construction feeds in **bilinear (Type II)** information, or derives a linear-statistic excess from a correlation deficit, the barrier does not apply. Type II input is exactly what defeats parity elsewhere: Friedlander–Iwaniec for x² + y⁴, Heath-Brown for x³ + 2y³, and the OpenAI μ(p − 1) = 1 paper (17 September 2026, family 011, not the December ATG batch).
2. **The precision bookkeeping.** "Agree to within η_n" has to match the robustness theorem's actual tolerances: the Euclidean error α and the 2-adic error β in OpenAI's Theorem 1.1 of `Arithmetic tensor geometry`. The precision needed may exceed what λ-cancellation provides at the scales used, especially for short intervals.
3. **Non-spectral steps.** A proof may combine spectral inequalities with steps outside the asymptotic-restriction framework: exact, non-asymptotic arguments, or field-trace manipulations. The lemma covers only the spectral part.
4. **The parity pair has to be adapted** to each correlation, including bounded-cofactor and window constraints for (BCG). We expect the standard construction to adapt, but have not written it out.

## 6. Questions for an expert

1. Does either construction satisfy (X)? In particular, does any Type II, bilinear, sum over primes enter the tensors, or can a correlation deficit be converted into an excess of some linear statistic?
2. If (L) holds, is there a published or easy form of the lemma with the right tolerances, a "parity barrier for spectral arguments"?
3. If (L) fails, which bilinear input is used, and could it be aimed at a binary problem such as Sophie Germain pairs {q, dq + 1}? That is what would matter for (BH-SW), and hence for (BCG-AA) by `bcp-to-floor.md`.

---

**Bottom line for the project.** The December tensor methods prove upper bounds on linear prime statistics and win by contradicting an excess. A deficit in a prime correlation produces no such excess, by the parity pair. So unless a method converts a correlation deficit into a detectable deviation in some linear statistic, they do not reach (PHL), (BCG) or (BH-SW), for the same reason sieves do not. Our hypotheses stay hypotheses. The barrier would be lifted by bilinear input, not by more multiplicative or local structure, and the bilinear input that exists (the marked Type II estimate) stops short of bounded cofactors.
