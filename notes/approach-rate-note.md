# The rate of approach to 7 − 4√3

*Auxiliary note. `arithmetic-of-density.md` states the class-11 ceiling as δ(n) ≤ 7 − 4√3 − o(1) and does not say what the o(1) is. This note works it out, tests it, and says which half of the answer the singular series supplies and which half is a Cramér-model assumption. It is kept out of `aod` deliberately: the leading term is Bateman–Horn arithmetic of the kind `aod` already uses, but the distributional half is a heuristic about a shrinking window, which is a class of assumption `aod` does not otherwise carry.*

**Status: heuristic with an empirical fit, now tested against exact μ\* over the full 10⁶ range. Not a theorem, and not a conjecture the framework depends on.** Nothing in `aod`, `enumeration-proof.md` or the short note uses any of this; the ceiling itself is unaffected.

---

## 1. Where the loss comes from

At n ≡ 11 (mod 12) the ceiling shape is n = 4c + r with c a prime power, r = n − 4c prime, and the foreign twist a power of q = (r−1)/6, so the configuration needs

> **c, r = n − 4c, and q = (r−1)/6 all prime.**

Writing x = c/n, the two binding terms of the density are 4x² (the fused intra term, 4·C(c,2) against C(n,2)) and (1−4x)²/3 (the foreign term at η = 1/3). They cross at

> x\* = (2 − √3)/2 = 0.133975…,  δ\* = 7 − 4√3 = 0.0717968…

Near x\* the two terms have slopes 8 − 4√3 = 1.0718 and (8/3)(2√3 − 3) = 1.2376 in x, so the density falls **linearly** in the distance from the optimum. If the nearest admissible c below x\*n is at distance D_L and the nearest above at D_R,

> δ\* − δ(n) ≈ min( (8 − 4√3)·D_L , (8/3)(2√3−3)·D_R ) / n.

So the whole question is the distribution of the gap between admissible c near x\*n. **The loss is Θ(gap/n), and gaps between admissible c are what the singular series counts.**

## 2. The constant, from Bateman–Horn

The triple (c, n − 4c, (n − 4c − 1)/6) is a linear system in c of degree 3. Its Bateman–Horn density at scale n is λ(n) = S(n) / (log c\* · log r\* · log q\*), with

> **S(n) = 3·C₀ · ∏_{ℓ | n(n−1), ℓ ≥ 5} (ℓ−2)/(ℓ−3),  C₀ = ∏_{ℓ ≥ 5} (1 − 3/ℓ)(1 − 1/ℓ)^{−3} = 0.6351664…**

The prefactor is 4 · (3/4): the ℓ = 2 factor is 4 because all three forms are forced odd, and the ℓ = 3 factor is 3/4 because c ≡ 1 (mod 3) is forced and q ≢ 0 (mod 3) is required. This is the **same constant `aod` §3.4 computes** — 4·(9/8)·C₀ = 2.858249 there, in the normalisation that section uses — and it is the one place the two calculations can be cross-checked against each other. They agree.

Modelling the admissible c near x\*n as a Poisson process of intensity λ(n), the two one-sided gaps are independent exponentials and the slope-weighted minimum is exponential with

> **E[δ\* − δ(n)] = log(x\*n)·log((1−4x\*)n)·log((1−4x\*)n/6) / ( 1.7410 · S(n) · n ) ≈ 0.30 · log³n / n**,

where 1.7410 = 1/(8−4√3) + 3/(8(2√3−3)). **So the o(1) is Θ(log³ n / n)** — not 1/n, and not log n / n — with the constant given entirely by the singular series.

## 3. What is tested, and against what

Two independent data sources, covering different ranges:

**(a) The ladder to 10⁶** (`ladder_weak_v10_1e6.txt`), which supplies the family score at every class-11 n below the ceiling. Over n ∈ [3·10⁵, 10⁶], 32,486 values, the observed loss divided by the predicted mean matches Exp(1) across the whole quantile function:

| quantile | empirical | Exp(1) | ratio |
|---|---|---|---|
| 0.10 | 0.10 | 0.11 | 0.97 |
| 0.25 | 0.27 | 0.29 | 0.94 |
| 0.50 | 0.65 | 0.69 | 0.94 |
| 0.75 | 1.28 | 1.39 | 0.92 |
| 0.90 | 2.13 | 2.30 | 0.92 |
| 0.99 | 4.34 | 4.61 | 0.94 |
| max | 10.35 | ln N = 10.39 | — |

The uniform ~7% deficit is the size of the known second-order Bateman–Horn correction at log ≈ 12. The extreme matching ln N is the check that most constrains the tail.

**(b) Exact B(n) to 10⁴** (`mu_exact.py`), which removes the concern that (a) fits the family score rather than δ(n). **At every class-11 n ≤ 10⁴ the exact B equals the ladder value, and the two agree on which n fall below the ceiling** — 185 joined values, ladder tight at all 185, and identical membership of the below-ceiling set. So (a) was fitting δ(n) after all.

**Decade medians against the prediction** (the leading-order test, from the ladder):

| decade | class-11 in worklist | observed median δ | predicted median |
|---|---|---|---|
| [10³, 10⁴) | 184 | 0.0665 | 0.0651 |
| [10⁴, 10⁵) | 3,149 | 0.0698 | 0.0694 |
| [10⁵, 10⁶) | 40,752 | 0.0714 | 0.0712 |

## 4. Two things that make the fit worse at moderate n, both understood

**Competing shapes truncate the loss from below.** The prediction is for the F = 4 shape's deficit. What is observed is δ\* − max over *all* shapes, and at moderate n other shapes are often close: among class-11 n ≥ 5000 with n ≤ 10⁴, only 42% fall below the ceiling at all, and of those the winner is F = 4 in 69 cases but F = 2 in 21 and F = 6 in 19. A minimum over several near-independent deficits sits below any one of them, so the observed loss is systematically *smaller* than the F = 4 prediction — median ratio 0.30 in [10³, 5·10³), 0.47 in [5·10³, 10⁴), 0.62 in [10⁴, 10⁵), 0.65 in [3·10⁵, 10⁶], converging upward to ln 2 = 0.69 as the competing shapes thin out. **The convergence is the evidence; the moderate-n compression is not a failure of the model but a feature the model does not include.**

**The n at or above the ceiling are a selected set.** They are S2-rescued (n with a large prime-power divisor, where the multiplicative engine wins outright) or §3.3.8 escapes. Both are density-zero families, so they disappear asymptotically, but at 10⁴ they are the majority of the class. Among class-11 n ≥ 5000 at or above the ceiling the winning shapes are F = 2 (57), F = 5 (32), F = 7 (26) — a different population, and correctly outside the model.

## 4a. Which half of the formula the data actually confirms

*Added after the exact table reached n = 25,620. The two factors of the prediction — the arithmetic 1/S(n) and the logarithmic log³n — are testable separately, and only one of them has been tested.*

**The 1/S(n) dependence: confirmed.** Split the class-11 values with n ≥ 8000 into quartiles by S(n) — which ranges over a factor of 1.8 — and normalise each loss by log³n/n so that only the S-dependence remains:

| median S(n) | observed loss·n/log³n | model 1/(k·S) | ratio |
|---|---|---|---|
| 1.98 | 0.0839 | 0.2905 | 0.289 |
| 2.28 | 0.0750 | 0.2524 | 0.297 |
| 2.93 | 0.0555 | 0.1959 | 0.283 |
| 3.58 | 0.0434 | 0.1604 | 0.270 |

The ratio is constant to ±5% across the range, so the loss really does vary inversely with the local density, **including the dependence on the factorisations of n and n−1** through ∏(ℓ−2)/(ℓ−3). This is the singular series' own arithmetic content and it could not come from anywhere else. The constant offset of ≈0.28 is the competing-shape suppression of §4, which should rise toward 1 as those shapes thin out.

**The log³ factor: not tested, and not testable over this range.** Over n ∈ [8000, 25620], log³n changes by a factor of only **1.44**. Distinguishing log³ from log² or log⁴ requires the normalised ratio to drift by about 1.2 across the range, and the by-n quartile split gives 0.265, 0.299, 0.244, 0.393 — noise of exactly that size. A naive fit of the exponent over the whole table returns 5.7 rather than 3, but that is dominated by the low-n bins where competing shapes suppress the loss, so it is confounded rather than contradictory.

**So the honest statement of what is established** is that the loss scales as 1/(S(n)·n) times a slowly varying factor, with the arithmetic confirmed and the logarithmic power untested. **Extending the table will not fix this**: even at 10⁶ the log³ signal is a factor ~1.2 per decade against comparable noise. What extending *does* test is the ≈0.28 offset, which the competing-shape account predicts should climb — that is the falsifiable part, and it is falsifiable at 10⁵.

## 4b. The falsifiable part, tested at 10⁶ — and why the offset's limit is ln 2, not 1

*Added when μ\* became known exactly at every composite non-prime-power n ≤ 10⁶ (921,265 rows), which is the first data that can settle §4a's prediction.*

**The prediction holds. The offset climbs, and the competing-shape account is confirmed as its cause.** Over all 63,672 class-11 values to 10⁶, of which 44,089 (69.2%) fall below the ceiling:

| decade | count below ceiling | median observed loss | median model | ratio |
|---|---|---|---|---|
| [8·10³, 10⁴) | 61 | 5.03·10⁻³ | 9.35·10⁻³ | **0.536** |
| [10⁴, 10⁵) | 3,149 | 1.95·10⁻³ | 3.06·10⁻³ | **0.617** |
| [10⁵, 3·10⁵) | 8,266 | 8.20·10⁻⁴ | 1.26·10⁻³ | **0.660** |
| [3·10⁵, 10⁶] | 32,486 | 3.50·10⁻⁴ | 5.43·10⁻⁴ | **0.652** |

against ≈0.28 measured at n ≤ 25,620. And the mechanism is visible directly: among class-11 values below the ceiling, the **F = 4 share of winners** runs 63% on [5·10³, 10⁴), 87% on [10⁴, 10⁵) and **99.4%** on [10⁵, 10⁶] (40,488 of 40,752), while the fraction of the class falling below the ceiling at all rises 43% → 58% → 71%. The competing shapes thin out exactly as §4 said they would, and the suppression they caused goes with them.

> **But the offset converges to 0.65, not to 1 — and that is the correct limit; §4a's "toward 1" compares a median with a mean.** The ratio above is a **median** observed loss against a **mean** model, and §3(a) establishes the loss/model ratio is Exp(1); the median of Exp(1) is **ln 2 = 0.6931**, not 1. So the target was never 1. Comparing like with like on the F = 4 population over [10⁵, 10⁶]: **median ratio 0.651 against ln 2 = 0.693, mean ratio 0.919 against 1** — both short by 6–8%, which is the *same uniform deficit* §3(a) already reports as the second-order Bateman–Horn correction at log ≈ 12. The quantile-by-quantile comparison on that population is flat at 0.91–0.97 across the whole Exp(1) curve, against 0.52–0.85 and sharply sloped on [10⁴, 10⁵) where competing shapes still bite.
>
> So the three numbers that were loose in §4a all close at once: the offset climbs as predicted, its limit is ln 2 rather than 1 for a reason that has nothing to do with this framework, and the residual is the known second-order correction. **Nothing here is new arithmetic — it is the same singular series measured on 13× more data with the contaminating population removed.**

**The log³ factor is still not tested and still not testable**, and the extension does not change that: over [10⁴, 10⁶] log³n moves by a factor 3.4 while the Exp(1) spread is a factor of about 22 between its 10th and 90th percentiles (0.105 against 2.303). That remains §6's open item.

## 5. What the singular series does and does not give

**Does:** the mean, exactly, including the arithmetic dependence on n through S(n). Every leading-order number above is Bateman–Horn and nothing else — and §4a confirms the S(n) dependence directly against exact B(n), which is the strongest support anything here has.

**Does not:** the distribution. "The gaps near x\*n are Poisson" is a Cramér-model statement about a window of width ~log³n, and Bateman–Horn — which counts solutions up to x — says nothing about it. Anything of the form "δ(n) ≥ δ\* − C·log⁴n/n for **all** n in the class" comes from the extreme-value tail of that model, not from the series. The data in §3(a) supports the Poisson step about as directly as data can, and it remains a rabbit. *(One rigorous fragment now exists for single primes: an OpenAI preprint, family 026, proves that for every fixed C a positive proportion of prime gaps exceed C log p, which is the qualitative shape of the exponential tail. It says nothing about the prime-triple window used here; see `literature-findings.md` §24.)*

**So: leading term from the singular series; distribution and worst case from Cramér.** That is the honest split, and it is the reason this note sits outside `aod`.

## 6. Not done

- No attempt at a rigorous upper bound on the loss. The natural route — an admissible c must exist within O(log³n) of x\*n — is a shifted-prime-triple statement of exactly the kind §6 of `bcp-to-floor.md` shows the sumset route cannot supply.
- The second-order Bateman–Horn correction is quoted as "about the right size" for the deficit; it has not been computed. **This is now the sharpest open item here**, because §4b has isolated it: on the uncontaminated F = 4 population at [10⁵, 10⁶] the shortfall is 6–8% and *flat across every quantile of the Exp(1) curve* (0.91–0.97), which is what a multiplicative correction to the density looks like and not what a modelling error looks like. Computing it would turn the note's last loose constant into a prediction.
- The classes other than 11 are untouched. The same analysis applies with different slopes and a different local system at each of the six ceilings; nothing suggests a different shape of answer.
- The competing-shape effect of §4 is described, not modelled. A model would need the joint distribution of several shapes' deficits, which is more machinery than the question warrants — and §4b removes the need at large n, where the F = 4 share reaches 99.4% and the contamination is gone.
