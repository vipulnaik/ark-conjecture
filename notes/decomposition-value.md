# μ\*_dec: the value of the decomposition gadget

*A working note, kept separate from the main documents until the framing settles. Lean: `MuStarDec` (definition and bounds); the refactored mechanism in `NTGadgetsGen` and `NTShparlinski`. Computation: `scripts/mu_dec.c`.*

## 1. Why a gadget value

μ\*_VT(n) = n(q(n) − 1)/2 made the vertex-transitive rung concrete. It is an exact, computable quantity, and the number theory only enters when you ask how large it is. This note does the same for the intermediate rungs: BBKN's 5/4, the conditional 3/2, Shparlinski's almost-all 2 − ε. Every one of them is a lower bound on a single quantity, the best value the two-part decomposition construction can certify.

**What μ\*_dec is for (and what it is not for).** μ\*_dec is a *convenience through which proofs factor*, not a quantity of direct computational interest.
- **It is graspable on its own.** Its definition (§2) is one formula over two-part configurations n = F·p^b + r. Its lower bound μ\*_dec ≤ μ\* needs only Part E's two constructions (`PartEF`, `PartE1`). It needs none of `enumeration-proof.md`:
  - no Part 0 shape census and its completeness;
  - no Lemmas C/D or fallback analysis;
  - no Theorem E.5 or Corollary E.6.

  A reader can follow every number-theoretic row from the definition of μ\*_dec and the two constructions, without the classification of Oliver configurations.
- **It is not the right object to compute.** On the computed range μ\* itself is known exactly. `enumeration-proof.md` proves μ\*(n) = B(n) at every eligible n ≤ 10⁶, and B(n) is the `mu_bound` column of `outputs/mu_table_ladder.csv`. μ\*_dec is a lower bound on that, strictly smaller at about one n in five (§4.1). So whenever an actual value is wanted, the table answers it and μ\*_dec only loses information.
- **What it does buy.** It is the interface between the group theory and the arithmetic. Every arithmetic input sees only this quantity, and through it the pair quantities and rFirst of §5. The lemma μ\*_dec ≤ μ\* is the one place the group theory enters. §4.1 shows the gap between the two costs at most a bounded factor on the computed range, so nothing exponent-level is lost by factoring through it.

## 2. Definition

An **admissible decomposition** of n is a tuple (F, p, b, q, r) with:
- p, q, r prime, q odd, q | r − 1;
- F ≥ 1, b ≥ 1, n = F·p^b + r;
- r ∤ p^b − 1 and r ∤ F (coherence).

Its **score** is SAFE of the configuration `SigmaHalf.cfg p q F p^b r`. With c = p^b, F′ = F for odd F and F/2 for even F, that is

min{ F·C(c, 2), F′·c² (only if F ≥ 2), min(q·r, C(r, 2)), F·c·r }.

**μ\*_dec(n)** is the largest score over admissible decompositions, or 0 if there is none.

The group realising each score is `PartEF.partE_F_exists` for F ≥ 2 and `PartE1.partE_F1_exists` for F = 1. Hence (`MuStarDec.muStarDec_le`):

**μ\*_dec(n) ≤ μ\*(n).**

## 3. Where the number theory now sits

The mechanism's bound gbound = min{(n/A)·P/4, Q·R, R²/4, (n/A)·R} is now proved as a bound on μ\*_dec:
- `NTGadgetsGen.gbound_le_muStarDec_gen` (F ≥ 2);
- `NTShparlinski.gbound_le_muStarDec_one` (F = 1);
- `NTShparlinski.gbound_le_muStarDec_any` (either shape).

The old μ\* statements (`mu_ge_gen`, `mu_ge_one`, `mu_ge_any`) are one-line corollaries through `muStarDec_le`. So every decomposition-based row bounds μ\*_dec before it bounds μ\*:
- ERH and Chowla (`NTGadgetsGen`);
- Bombieri–Vinogradov and E–H (`NTLevel`);
- Shparlinski's Thm 2 from Balog–Sárközy (`NTShparlinski`);
- Bhargava (`NTBhargava`).

The rows are also stated directly for μ\*_dec (`NTPairs`), through the pair quantities and rFirst:
- `dec_bv` (n·⌊n^β⌋/8 for β < 1/4) and `dec_erh` (β < 1/4);
- `dec_eh` and `dec_montgomery` (β < 1/2);
- `dec_chowla`: min(n·⌊n^β⌋/8, ⌊n^β⌋³) for β < 1/2;
- `dec_window`, for almost all n: gbound at P = n^γ, every γ < 1, from Balog–Sárközy and the window input.

## 4. What μ\*_dec looks like numerically

Computed for 6 ≤ n ≤ 200000 by `scripts/mu_dec.c`. It runs in under two minutes and prints, for each n, the value and an optimal (F, p, b, q, r). q is taken as the largest odd prime factor of r − 1, which maximises the score for a given r. The results:

- **μ\*_dec(n) = 0 only at n = 6, 7, 8.**
- **It is a constant fraction of C(n, 2) throughout the range.** The ratio μ\*_dec/C(n, 2) by range:

  | range of n | smallest | median |
  |---|---|---|
  | [100, 1000) | 0.0495 | 0.132 |
  | [1000, 10⁴) | 0.0432 (at n = 1019) | 0.143 |
  | [10⁴, 10⁵) | 0.0565 | 0.160 |
  | [10⁵, 2·10⁵) | 0.0615 | 0.167 |

  The largest ratio is 1/4 in every range. The smallest ratios rise with n.
- **Against μ\* itself.** The `mu_bound` column of `outputs/mu_table_ladder.csv` is B(n), which equals μ\*(n) on this range by `enumeration-proof.md`. It allows the richer configurations of `E6`.
  - μ\*_dec never exceeds it, a consistency check;
  - it equals it at most n ≥ 1000, but at fewer than half below that: 331 of 742 table rows in [100, 1000), 5569 of 7913 in [1000, 10⁴), 64967 of 81580 in [10⁴, 10⁵), 74700 of 91580 in [10⁵, 2·10⁵);
  - its smallest ratio to it rises from 0.144 (n = 314) to 0.25 on [10⁵, 2·10⁵).
- **Shape of the optimum** (n ≥ 1000):
  - F = 1 in 42% of cases, and a prime power p^b with b ≥ 2 in 3.4%;
  - the binding term is the intra-class term F·C(c, 2) in about half the cases and the foreign orbital min(qr, C(r, 2)) in the rest. The cross term F·c·r never binds at the optimum.

### 4.1 The gap between μ\*_dec and μ\*

**Where the gap comes from.** μ\*_dec sees only two-part configurations: one p-characteristic class of F orbits of size p^b, plus one foreign orbit of prime size r. μ\* (= B on the computed range) also allows:
- several p-classes;
- several foreign orbits, including fused and repeated ones (the `fo` parts of `E6`);
- the bounded-cofactor fallbacks that Part E‴ classifies.

These win exactly where no single r gives a good two-part split. Typically n − r then has no large prime-power factor coherent with r for any usable r, and splitting the remainder over several parts does better.

**How large it is.**
- **Equality is the norm.** μ\*_dec = μ\* at 70–82% of n ≥ 1000 in each range, and at fewer than half below 1000.
- **The worst ratio is bounded and improving.** It is 0.144 (n = 314) overall and rises to 0.25 on [10⁵, 2·10⁵).
- **The floors are close.** μ\*_dec's smallest density is 0.0432 (n = 1019), against μ\*'s proved floor of 0.0462 on n ≤ 10⁶ (`enumeration-proof.md`).

**What the gap does not affect, and what it might.**
- A factor-of-four gap cannot move an exponent. Nor does it matter for whether a positive coefficient exists, since both quantities are a positive fraction of C(n, 2) throughout the range.
- It would matter for the *value* of an AL- or AA-coefficient: a (BCG)-type statement proved through μ\*_dec would give the coefficient of the two-part construction, not of μ\*.
- That is the only place where routing a proof through μ\*_dec rather than the full configuration space could cost something. It does not arise for any row in this note.

**Reading.**
- Numerically, μ\*_dec is a positive fraction of C(n, 2) at every computed n and within a factor of four of μ\* above 10⁵. So the decomposition gadget is not where the intermediate exponents lose.
- The losses are in what can be *proved* about μ\*_dec. A lower bound μ\*_dec(n) ≥ c·n² for all large n is a (BCG-AL)-type statement: it needs r with r − 1 having a prime factor of linear size and n − r having one too.
- n^{5/4}, n^{3/2−ε} and n^{2−ε} are what current or conjectural inputs certify about this quantity, not its true size.

## 5. Pair-first and r-first quantities (`NTPairs`)

### 5.1 The pair quantities

The all-large routes fix the two small primes first and then search for r. Fix a **box ratio** C ≥ 2, a size y and two boxes:
- the **p-box**: primes p ∈ (y, C·y] with p ∤ n;
- the **q-box**: primes q ∈ (C·y, C²·y].

A pair (p, q) is **good for n** (`GoodPair`) if some prime r ∈ [n/4, n/2] has r ≡ n (mod p) and r ≡ 1 (mod q). Over y in range (4 ≤ y, C ≤ y, 4C·y ≤ n) with nonempty boxes, define:
- **Λ_∀(C; n)** (`lamAll C`): the largest y all of whose pairs are good;
- **Λ_most(C, A; n)** (`lamMost C A`): the largest y whose bad pairs number at most #p-box·#q-box/(log n)^A;
- **Λ_∃(C; n)** (`lamEx C`): the largest y with at least one good pair.

The definitions, the chain and the bound on μ\*_dec hold for every C ≥ 2. The input theorems take C ≥ 32, because that is where Mathlib's explicit Chebyshev bounds (`primes_Ioc_32`) show both boxes have ≫ y/log y primes. With the prime number theorem any C > 1 would do. The size conditions are collected in `SizeCond C K E Y n`, where E is the input's modulus range (n^ϑ or D(n)).

**Proved:**
- **The chain.** Λ_∀ ≤ Λ_most(·; A), and Λ_most(·; A) ≤ Λ_∃ for A ≥ 1 and n ≥ 3 (`lamAll_le_lamMost`, `lamMost_le_lamEx`).
- **The link to μ\*_dec.** μ\*_dec(n) ≥ n·Λ_∃(n)/8 (`muStarDec_ge_lamEx`): a good pair is a decomposition with p, q ≥ y and r ≥ n/4.
- **Each input bounds one quantity:**

  | input | quantity it bounds | theorem |
  |---|---|---|
  | interval input (ERH, BBKN's Lemma 5.1): every progression mod m ≤ D(n) has a prime in [n/4, n/2] | Λ_∀ | `lamAll_of_interval` |
  | level input at A + 3 | Λ_most(·; A) | `lamMost_of_level` |

  The level-input proof is the counting argument of `level_gadget`, made explicit. A bad pair gives a bad modulus pq (`badMod_of_bad`). Distinct pairs give distinct moduli, so the bad pairs are few compared with the ≫ y²/(log n)² pairs.
- **Exponent forms.** Λ_most(n; A) ≥ ⌊n^β⌋ for all large n, for every β < ϑ/2 (`lamMost_pow`):
  - Bombieri–Vinogradov gives every β < 1/4 (`lamMost_bv`);
  - E–H gives every β < 1/2 (`lamMost_eh`).

**What the quantifier separates.** ERH controls every modulus, so it bounds the strongest quantity. A level of distribution controls almost every modulus, so it bounds Λ_most. Only Λ_∃ feeds μ\*_dec, which is why both inputs give the same kind of μ\* bound.

**The availability cap (proved, no arithmetic input).** For every δ > 0, Λ_most(C, A; n) ≤ n^{1/2+δ} for all large n (`lamMost_cap`, C ≥ 32, A ≥ 1), and hence Λ_∀(C; n) ≤ n^{1/2+δ} (`lamAll_cap`).

The argument is the Chinese remainder theorem plus counting, and it ignores primality of r entirely:
1. **Few candidate r.** Fix p in the p-box. The integers r ∈ [n/4, n/2] with r ≡ n (mod p) number at most n/(2p) + 1 (`card_class_le`).
2. **Few prime factors.** Each r − 1 has at most log n/log y prime factors above y (`card_large_factors_le`).
3. **Few good q.** So at most (n/(2y) + 1)·log n/log y primes q can be good with p (`card_good_q_le`). That counts q for which even an *integer* solution exists in the window.
4. **Most pairs are bad.** Once y ≥ n^{1/2+δ}, this is less than half the q-box (`qbox_card`). So at least half of all pairs are bad, and y fails the Λ_most condition.

In μ\*_dec terms, the pair-first route can never certify more than n^{3/2+o(1)}. So AL-exponent 3/4 is its ceiling, whatever the arithmetic input. This settles the question raised in the discussion: the 3/2 bottleneck of the "most pairs" and "all pairs" quantities is availability, not primality. The conjectures only decide how close to the cap one gets:
- ERH reaches halfway;
- E–H reaches the cap for Λ_most;
- Chowla reaches it for a least-prime variant with r outside the window (to be added);
- a Montgomery-type conjecture would be needed for Λ_∀ with r in the window.

Λ_∃ is not capped this way: a single pair can be lucky.

### 5.3 Why the box ratio cannot move an exponent

C is a fixed constant, so changing it rescales the certified y by a constant factor and leaves every exponent where it is. Two facts make this precise.

- **Scope (`pairs_out_of_scope`, `pair_modulus_gt`).** Every modulus from the boxes exceeds C·y². An input that controls moduli up to M says nothing about any pair once C·y² ≥ M, i.e. once y ≥ (M/C)^{1/2}.
  - A level-ϑ input has M = n^ϑ, so whatever C is, it is silent beyond y = n^{ϑ/2}/C^{1/2}.
  - The interval input has M = D(n), so it is silent beyond y = (D(n)/C)^{1/2}.
- **What the theorems certify (`sizeCond_sq_le`).** The size conditions force y² ≤ E(n)/C³. So the certified y is at most n^{ϑ/2}/C^{3/2}: a larger C only costs a constant.

So the pair-first exponent from these inputs is ϑ/2, which is 1/4 from Bombieri–Vinogradov and 1/2 from E–H, for every choice of C.

This is a statement about the inputs and this argument, not a theorem that Λ is small. Λ may well be larger. Showing that would need information about moduli beyond the input's range: a larger level ϑ, which is the arithmetic itself, not a better constant.

Two other constants are also fixed: the [n/4, n/2] window for r, and the threshold 4C·y ≤ n. Neither can move an exponent either. Changing them changes y and the gbound factor 1/8 by constants only.

### 5.4 The least-prime (Chowla) variant

BBKN's Chowla route does not put r in the window: it takes the least prime of a class mod p·q·t, just above p·q. So the pair notion changes.
- **Definition.** A pair (p, q) is *least-prime good* (`GoodPairLP`) if some prime r has r ≡ n (mod p), r ≡ 1 (mod q), p·q ≤ r ≤ n/2 and r ∤ n.
- **The quantity.** **Λ_LP(C; n)** (`lamLP C`) is the largest y in range whose pairs are all least-prime good.

**Proved:**
- **The link to μ\*_dec.** μ\*_dec(n) ≥ min(n·Λ_LP/8, Λ_LP³) (`muStarDec_ge_lamLP`, C ≥ 2). This is the same exponent 3/2 at Λ_LP ≈ n^{1/2}.
- **The availability cap is immediate.** C·Λ_LP² ≤ n/2 (`lamLP_sq_lt`), since a good pair has C·y² < p·q ≤ r ≤ n/2.
- **One pair from a Chowla-type input.** Under `LinnikInput L C₀`, a pair is least-prime good (`lp_good_of_linnik`) when n < (4pq)² and C₀·(7pq)^L ≤ n/2. This is BBKN §5.4's trick with t = 7: the classes a + pq·j mod 7pq, j ∈ {6, 5, 4}, give primes r ≥ 4pq. Two of the classes avoid 7, and two such primes cannot both divide n.
- **All pairs in a box.** `lamLP_of_linnik` lifts this to every pair in the box.
- **The exponent.** **Chowla in BBKN's form (least prime ≤ C_ε·m^{1+ε} for every ε) gives Λ_LP ≥ ⌊n^β⌋ for all large n, every β < 1/2** (`lamLP_chowla`). So Chowla reaches the availability cap, up to n^{o(1)}.

### 5.5 Λ_∀ itself: ERH and the Montgomery-type input

**Proved:**
- **ERH**, through BBKN's Lemma 5.1 range D(x) ≥ x^{1/2−η}, gives Λ_∀ ≥ ⌊n^β⌋ eventually for every β < 1/4 (`lamAll_erh`): halfway to the cap.
- **The Montgomery-type input** `HypMontgomeryAP` gives Λ_∀ ≥ ⌊n^β⌋ eventually for every β < 1/2 (`lamAll_montgomery`): the cap, up to n^{o(1)}. The input says that for every ε > 0, every coprime class mod m ≤ x^{1−ε} has a prime in [x/4, x/2]. That follows from Montgomery's conjecture on primes in progressions by the usual deduction, which is not formalised.

**Summary of the pair-first route:**

| quantity | cap (no input) | ERH | Bombieri–Vinogradov | E–H | Chowla | Montgomery-type |
|---|---|---|---|---|---|---|
| Λ_∀ (r in the window) | n^{1/2+o(1)} | n^{1/4−o(1)} | — | — | — | n^{1/2−o(1)} |
| Λ_most | n^{1/2+o(1)} | (via Λ_∀) | n^{1/4−o(1)} | n^{1/2−o(1)} | — | (via Λ_∀) |
| Λ_LP (r just above pq) | (n/2C)^{1/2} | — | — | — | n^{1/2−o(1)} | — |

**The Montgomery-type input implies Chowla** (`montgomery_linnik`). Given m, take x = m^{1+ε′} (rounded up, and beyond the input's threshold). Then m ≤ x^{1−ε} with ε = ε′/(1 + ε′), so every class mod m has a prime at most x/2 ≲ m^{1+ε′}.
- The converse fails as stated: a first-occurrence bound says nothing about primes in [x/4, x/2]. So the Λ_∀ row subsumes the Λ_LP row.
- Λ_LP is the honest home for Chowla only if it is taken exactly as stated. Any realistic proof of Chowla's exponent would come with counts at that height. GRH reaches only m ≈ x^{1/2}, the ERH row.

Every entry feeds μ\*_dec at about n·Λ or Λ³, so the n-exponents are 5/4 at Λ = n^{1/4} and 3/2 at the cap.

### 5.2 The r-first dual

The almost-all routes go the other way: first pick r with a large q | r − 1, then look for a large prime p | n − r. **rFirst(α, K; n)** (`rFirst`) is the largest p ≤ n such that n has a decomposition with A = K, a prime at least p in the F-part, q ≥ (n/K)^α and r ≥ n/K.

**Proved:**
- **The link to μ\*_dec.** μ\*_dec(n) ≥ gbound at P = rFirst(n), i.e. at least min{(n/K)·rFirst(n)/4, (n/K)^{1+α}, (n/K)²/4} (`muStarDec_ge_rFirst`).
- **The input bound.** With Balog–Sárközy and the window input at (α, K, B, k), rFirst(n) ≥ n^γ for almost all n, for every 0 < γ < 1 (`rFirst_of_window`).
- **Consequence.** E–H's window field, the claimed PD(1) law and Bhargava's count all bound this quantity, and none of them bounds the pair quantities.
- **For all large n.** The level-route decompositions also bound rFirst at small α (`rFirst_ge_of_decompG`, `rFirst_level`):
  - Bombieri–Vinogradov gives rFirst ≥ ⌊n^β⌋ for all large n, for 0 < α < β < 1/4 (`rFirst_bv`);
  - E–H gives the same for β < 1/2 (`rFirst_eh`).
- **The trivial cap.** rFirst ≤ n (`rFirst_le`). Unlike the pair quantities, there is no availability cap below it.
- **The quantifier gap on one object.** For rFirst, "all large n" is known at exponent 1/4 unconditionally and 1/2 under E–H, while "almost all n" is known at every exponent below 1 (Baker–Harman–Li with Balog–Sárközy). Numerically rFirst sits at its trivial ceiling for every n computed (§7), so the gap is one of proof, not of truth.

So the two routes bound two different quantities:
- the pair-first route bounds Λ, for all large n, with exponent capped near 1/2;
- the r-first route bounds rFirst, for almost all n, with exponent reaching 1.

Both feed μ\*_dec.

## 6. Status

- **Proved in Lean:** `muStarDec`, `muStarDec_le`, `le_muStarDec`, and the refactor of the mechanism through μ\*_dec.
- **Proved in Lean (`NTPairs`):** the Λ quantities, the r-first dual, the chain, the bounds on μ\*_dec, the input theorems of §5, and the availability cap.
- **Proved:** the least-prime variant with the Chowla row, and the ERH and Montgomery-type rows for Λ_∀ (§§5.4–5.5).
- **Computed:** the pair quantities at C = 2 and rFirst, for n up to 10⁷ (§7).
- **Proved:** the μ\*_dec forms of the rows (§3).
- **Not yet:** Bhargava's Prop. 3 (marked replacement) as a named hypothesis, the next layer back towards PD Thm 3.1. A faithful statement needs Buchstab's function, smooth compactly supported weights and the marked-prime weight 𝒲; none of them is in Mathlib.
- **Not yet in the main documents:** `arithmetic-of-density.md` §3.6 and the project plan's gadget lists will point here once the framing settles.

## 7. Computing the pair quantities and rFirst

`scripts/pair_quantities.c` runs with box ratio C = 2: p ∈ (y, 2y] with p ∤ n, q ∈ (2y, 4y], and r ∈ [n/4, n/2]. For five n up to 10⁷ (100003, 1000003, 3000017, 9999991, 9999990) and y on a grid of ratio 1.15, it computes the fraction f(y) of good pairs. The count is exhaustive up to 4·10⁶ pairs and a deterministic sample beyond that. The run takes about six minutes.

**Results.** Λ_∀ is the largest grid y with every pair good, checked exhaustively; Λ_{1/2} is the largest with f ≥ 1/2. The exponent of a quantity Λ is log Λ/log n.

| n | Λ_∀ | Λ with f ≥ 1 − 1/log n | Λ_{1/2} | exponents | √n |
|---|---|---|---|---|---|
| 100003 | 14 | 18 | 28 | 0.229, 0.251, 0.289 | 316 |
| 1000003 | 28 | 43 | 86 | 0.241, 0.272, 0.322 | 1000 |
| 3000017 | 56 | 75 | 131 | 0.270, 0.289, 0.327 | 1732 |
| 9999991 | 75 | 114 | 230 | 0.268, 0.294, 0.337 | 3162 |
| 9999990 | 86 | 114 | 230 | 0.276, 0.294, 0.337 | 3162 |

**Reading.**
- **A heuristic predicts the half-point.** Treat the class n mod p, 1 mod q as holding a Poisson number of primes in the window, with mean n/(4pq·log n). With the typical pq ≈ 4.5y², f = 1/2 at y ≈ (n/(12.5·log n))^{1/2}. That predicts Λ_{1/2} ≈ 26, 78, 127, 223 for the four sizes of n, against 28, 86, 131, 230 observed, which is within the 15% grid. The constant is derived, not fitted.
- **The cap is approached slowly.** The exponents are well below 1/2 at accessible n, because the log n inside the square root costs log(12.5·log n)/(2·log n), about 0.17 at n = 10⁷. So the cap n^{1/2+o(1)} and the Montgomery-type and E–H rows are about the limit, and the convergence is logarithmic.
- **Λ_∀ sits a further factor of 2.5–3 below Λ_{1/2}.** That is the extra cost of requiring every one of roughly y²/log² y pairs to be good.
- **The profile beyond the cap.** f(y) falls roughly like y^{−2}, as the heuristic says, and is near 0 by y ≈ 4√n.

**rFirst** (K = 8, α = 1/2) comes out at 43717, 437287, 1312397, 4374961 and 8749991, with exponents 0.928 to 0.992. Each value sits at the trivial ceiling. For odd n, n − r is even, so its largest prime factor is at most (n − n/8)/2 = 7n/16, and the values are within a hair of 7n/16. For even n the ceiling is 7n/8. The r-first quantity loses nothing at these n.
