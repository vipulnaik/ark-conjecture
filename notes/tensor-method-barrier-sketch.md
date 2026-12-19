# A parity-type barrier for spectral (tensor) arguments: a sketch

> **Disclaimer.** This is a stand-in written by non-experts, until people who work with arithmetic tensor geometry, or with Alpöge's framework, weigh in. It proves one trivial lemma rigorously. Everything that applies the lemma to the actual December 2026 constructions rests on a **hypothesis about how those constructions use their arithmetic input, which we have not verified** (§4). Do not cite it as a barrier *theorem*.

*Context:*
- `literature-findings.md` §24 records the OpenAI and Alpöge results and their methods.
- `parametric-hardy-littlewood.md` states the hypotheses we are blocked on: (PHL), with (BH-SW) and (BCG) as instances.

The question is whether the new methods can reach those hypotheses. This note argues that, **if** they take in the primes only through *linear* statistics, they cannot, for the same reason sieves cannot.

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

**What is not blocked.**
- *Statements about the 𝓛-statistics themselves.* RH and GRH are of this kind: they are equivalent to square-root error in interval and progression sums of Λ. A fake model would have to change those statistics, so the lemma says nothing, which is consistent with the method having proved them.
- *Upper bounds* for correlations. Brun- and Selberg-type upper bounds are not parity-sensitive.
- *Statements about the arithmetic of ℤ that do not pass through a weight on primes.* The Vandermonde-and-Fermat step of the ERH proof, and abc, height and Diophantine statements generally, take no input of the form "a weight on the primes", so the lemma is silent on them.

This lines up with what both releases contain: zeros, heights, Diophantine finiteness, and squarefree and power-free statistics, with no prime-correlation lower bound anywhere.

## 5. Where the sketch can fail

1. **(L) may be false for the actual constructions.** This is the crux. The ERH paper's prime input looks linear: weighted sums S(X, s; E) of log p over log-measure sets, and digits at a fixed prime q. Alpöge's looks the same: Chebyshev integrals, Frobenius-weighted prime sums. But we have read outlines, not proofs. If either feeds in **bilinear (Type II)** information, the barrier does not apply. Type II input is exactly what defeats parity elsewhere: Friedlander–Iwaniec for x² + y⁴, Heath-Brown for x³ + 2y³, and the OpenAI μ(p − 1) = 1 paper in this same release.
2. **The precision bookkeeping.** "Agree to within η_n" has to match the robustness theorem's actual tolerances: the Euclidean error α and the 2-adic error β of `Arithmetic tensor geometry`, Theorem 1.1. The precision needed may exceed what λ-cancellation provides at the scales used, especially for short intervals.
3. **Non-spectral steps.** A proof may combine spectral inequalities with steps outside the asymptotic-restriction framework: exact, non-asymptotic arguments, or field-trace manipulations. The lemma covers only the spectral part.
4. **The parity pair has to be adapted** to each correlation, including bounded-cofactor and window constraints for (BCG). We expect the standard construction to adapt, but have not written it out.

## 6. Questions for an expert

1. Does either construction satisfy (L)? In particular, does any Type II, bilinear, sum over primes enter the tensors?
2. If (L) holds, is there a published or easy form of the lemma with the right tolerances, a "parity barrier for spectral arguments"?
3. If (L) fails, which bilinear input is used, and could it be aimed at a binary problem such as Sophie Germain pairs {q, dq + 1}? That is what would matter for (BH-SW), and hence for (BCG-AA) by `bcp-to-floor.md`.

---

**Bottom line for the project.** Unless (L) fails, the December methods do not reach (PHL), (BCG) or (BH-SW), for the same reason sieves do not. Our hypotheses stay hypotheses. The barrier would be lifted by bilinear input, not by more multiplicative or local structure.
