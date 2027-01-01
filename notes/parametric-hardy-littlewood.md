# Parametric Hardy–Littlewood: one hypothesis behind every (BCG) variant

*Working note, one pass, not refereed. It states a single, natural number-theoretic hypothesis, **(PHL)**, of which every bounded-cofactor Goldbach hypothesis in the project is an instance. It also explains what classical conjectures (PHL) subsumes, why it is believable, and how the one conditional proof we have, `bcp-to-floor.md`, extends to it.*

*Companions:*
- *`arithmetic-of-density.md` §3.5, the (BCG) hypotheses and the fixed/parametric distinction, which this note generalises;*
- *`bcp-to-floor.md`, the circle-method proof of (BH-SW) ⟹ (BCG-AA);*
- *`mu-theta-n2-note.md`, (BCG_{1/5});*
- *`threshold-beyond-mu.md` §1.6, the μ\*_cyc cells.*

*Status: the statements are ours; the literature they lean on was web-checked on 2026-12-12 (§7). The extension of `bcp-to-floor.md` in §5 is argued, not re-proved. We are not number theorists, so §8 lists what a number theorist should check first.*

---

## 0. Summary

**The hypothesis.** Fix finitely many affine-linear forms in a free variable x and a target n, with fixed integer coefficients, and a fixed window for x/n. **(PHL)** says that the number of x in the window at which all the forms are prime is asymptotic to the Hardy–Littlewood prediction, with the singular series depending on n through residues only. It comes in two strengths:
- **(PHL-AL)**: for all large n;
- **(PHL-AA)**: for all n outside a set of density zero.

It also comes in a weaker, positivity-only form, which is all the project ever uses.

**What it subsumes.** Every (BCG) variant in the notes is (PHL) for one finite table of systems: one system, or a disjunction of a few, per residue class of n mod 12 (§3). (PHL) also contains the Hardy–Littlewood k-tuples conjecture (twin primes, Sophie Germain), binary Goldbach and Lemoine's conjecture. It contains nothing of higher degree (§2).

**Where it sits.** It is "Green–Tao–Ziegler with one free variable fewer". Their theorem proves the Hardy–Littlewood asymptotic for systems of finite complexity, which needs at least two free variables in the relevant sense. With a single free variable every system is of infinite complexity, the class of binary Goldbach and twin primes, which is exactly why (PHL) is open (§4).

**How it relates to what we can prove conditionally.** `bcp-to-floor.md` proves (BH-SW) ⟹ (BCG-AA), and its argument is an instance of a general principle (§5): *if the n-free part of a system satisfies Bateman–Horn with Siegel–Walfisz-quality uniformity, then adding one form that is linear in n gives (PHL-AA) for the whole system.* That principle is the parametric analogue of the known theorem that sumsets of well-distributed sets of primes contain almost all even numbers. (PHL-AL) is not reachable this way at all.

---

## 1. The statement

**Data.** A *parametric linear system* consists of:
- forms ψ₁, …, ψ_k, with ψ_i(x, n) = a_i x + b_i n + c_i and a_i, b_i, c_i fixed integers, a_i ≠ 0, and no two of the ψ_i proportional as polynomials in x for generic n;
- a *window* [α, β] ⊂ (0, ∞), fixed.

The forms may carry a fixed common denominator, as in ψ = (n − dq − 1)/F; integrality is then one more local condition.
- *Primitivity:* each ψ_i, written over its denominator as an integer-valued form, has gcd(a_i, b_i, c_i) = 1.

**Why primitivity is declared although the formula already handles it.** If g = gcd(a_i, b_i, c_i) > 1, then every prime ℓ | g divides ψ_i identically. So ν_ℓ(n) = ℓ, and 𝔖_Ψ(n) = 0 at every n. The prediction is then 0, which is correct up to a bounded error: ψ_i = g·ψ_i′ is prime only when ψ_i′ = 1 and g is prime, at most one x per n. So nothing breaks without the condition. It is declared because:
- it costs nothing, since every system in §3 is primitive;
- it keeps a trivially degenerate system out of the AL statement, where "R ~ P" with P = 0 is awkward to read;
- it matches the normalisation in Green–Tao.

**The weaker condition does not follow.** Primitivity of each form is not the same as 𝔖_Ψ(n) > 0. The (BCG) systems are all primitive, yet 𝔖 still vanishes on some classes mod 12, through ℓ = 2, 3 acting on two forms jointly. That joint obstruction is what the class restriction in §3 handles.

**The count.** For each n, let

> R_Ψ(n) = #{x ∈ [αn, βn] : ψ_i(x, n) is a positive prime for every i}.

**The prediction.** Write 𝔖_Ψ(n) = ∏_ℓ (1 − ν_ℓ(n)/ℓ)(1 − 1/ℓ)^{−k}, where ν_ℓ(n) is the number of residues x mod ℓ at which some ψ_i(x, n) ≡ 0 (mod ℓ). This is the Hardy–Littlewood singular series. It depends on n only through n mod ℓ at each ℓ, and it vanishes exactly when some prime ℓ obstructs. The predicted count is

> P_Ψ(n) = 𝔖_Ψ(n) · ∫_{αn}^{βn} dt / ∏_i log ψ_i(t, n).

**The hypothesis, in three strengths:**

> **(PHL-AL)** For every such system, R_Ψ(n) = (1 + o(1))·P_Ψ(n) as n → ∞ through the n with 𝔖_Ψ(n) > 0.
>
> **(PHL-AA)** The same, for all n ≤ X outside a set of size O_A(X/(log X)^A), for every A.
>
> **(PHL⁺)** The weak forms: R_Ψ(n) > 0 at every large n with 𝔖_Ψ(n) > 0 (the AL form), or at almost all such n (the AA form).

**The project uses only (PHL⁺).** Every (BCG) clause asks for *one* representation, never a count. The asymptotic form is stated because it is the one number theorists believe, and the heuristic evidence (§4) is evidence for it; the positivity form inherits that evidence. Where the notes say "(BCG-AL)", read "(PHL⁺-AL) for the table of §3".

**Prime powers.** Several (BCG) clauses allow a prime *power* where (PHL) asks for a prime. Requiring a prime is a stronger demand, and prime powers that are not primes are negligible in every count here, so nothing is lost (`bcp-to-floor.md` §1, remark iii).

**Disjunctions.** Most (BCG) clauses are disjunctions over a few cofactors d. (PHL) for each disjunct separately implies the disjunction. The disjunction is genuinely weaker only for the AL form, and only at classes with more than one admissible d.

---

## 2. What (PHL) subsumes, and what it deliberately does not

| statement | system (x free, n target) | form needed | status |
|---|---|---|---|
| twin primes | {x, x + 2}, no n-dependence | AL, at scale n | open |
| Hardy–Littlewood k-tuples | {x + h₁, …, x + h_k} | AL | open; Maynard–Tao give bounded gaps |
| Sophie Germain primes | {x, 2x + 1} | AL | open |
| our fixed pairs, under (BH-SW) | {x, dx + 1}, d ∈ {2, 4, 6, 12} | AA with SW uniformity | open; this is the input of `bcp-to-floor.md` |
| binary Goldbach | {x, n − x} | AL | open; AA known (§4.2) |
| Lemoine (n = p + 2q) | {x, n − 2x} | AL | open; AA known by the same method |
| **(BCG) cells** | {q, dq + 1, (n − dq − 1)/F} | AL or AA | open; AA follows from (BH-SW) (§5) |
| ternary Goldbach | two free variables | — | *outside* (PHL): a theorem (Vinogradov, Helfgott) |
| Green–Tao–Ziegler systems | ≥ 2 free variables, finite complexity | — | *outside* (PHL): theorems |

**Deliberately excluded: higher degree.** Schinzel's Hypothesis H and Bateman–Horn concern polynomials of arbitrary degree. Nothing in the project needs a non-linear form once c is taken prime, and allowing degree ≥ 2 would make (PHL) contain Landau's n² + 1 problem. That would multiply its difficulty for no gain. *This is the main way (PHL) avoids being overly generic.* The project's one apparently polynomial family, the e ≥ 2 rows of `arithmetic-of-density.md` §3.5.6, is not used in any ceiling-setting cell.

**The reason for the exclusion is scope and provability, not doubt about truth.**
- *Friedlander–Granville is not a degree phenomenon.* Their counterexamples break uniformity: moduli growing nearly to x, or intervals of polylogarithmic length. A fixed polynomial system of any degree over a linear-length window is untouched, exactly as in the linear case (§4.3).
- *Belief is similar in every degree.* Fixed-system Bateman–Horn is believed in all degrees, and numerics for n² + 1 match its prediction. No known mechanism makes the parametric polynomial versions fail; n = p + m² is believed for all large non-square n.
- *What changes is the distance to theorems.* The linear case sits next to proved results: Green–Tao with enough free variables, and almost-all Goldbach for well-distributed subsets of the primes (§4.2). In one variable at degree ≥ 2, even "infinitely many primes n² + 1" is open. (Almost-all results do exist in some polynomial cases; we believe almost all n are of the form p + m², by circle-method work, but have not checked the reference.)
- *Presentation.* "We assume a linear Hardy–Littlewood statement" and "we assume a hypothesis containing Landau's problem" read very differently to a referee, though the evidence for both is comparable. Since nothing needs degree ≥ 2, the narrower statement is strictly better.

**Two axes, not one.** The name follows the modern (Green–Tao) usage, in which "Hardy–Littlewood" means affine-linear forms with arbitrary integer coefficients. Coefficients other than 1, including negative ones, are therefore never in question: binary Goldbach's n − x already has −1. The distinction that matters is between two axes:

| | linear | degree ≥ 2 |
|---|---|---|
| **fixed system** (no target) | Dickson's conjecture (1904) qualitatively; Bateman–Horn in degree 1 quantitatively. The Hardy–Littlewood k-tuples conjecture is its translate case | Bateman–Horn; Schinzel's Hypothesis H qualitatively |
| **parametric** (represent n) | **(PHL)** | no standard name; contains n = p + m² |

So adding degree while keeping the target n would not land in Bateman–Horn as such, which has no target, but in the unnamed lower-right cell.

**Positivity only: "parametric Dickson".** The project uses only the positivity form of (PHL): some x in the window makes all the forms prime. That is the parametric analogue of Dickson's conjecture, the degree-1 case of Schinzel's H. So it is fair to describe what we use as parametric Dickson, or as the existence part of a linear parametric Bateman–Horn. (PHL) keeps its name, following the Green–Tao usage above.

**What the coefficients do and do not change.** Coefficients other than 1 do not change the difficulty: Sophie Germain pairs (q, 2q + 1), with coefficient 2, are believed about as hard as twin primes, and face the same parity obstruction. Two other features do.
- *The target n.* A form such as n − q, with n fixed and the variable entering with coefficient −1, is what puts a system in binary-Goldbach territory. The −1s matter because they come with the target.
- *Designated pairs.* Sieves of Maynard–Tao type handle admissible sets of general linear forms a_i x + b_i, but they deliver *some* primes among the forms, not designated ones. Whether that output compresses into a clean theorem depends on the target relation being closed under composition (`arithmetic-of-density.md` §6, after the Zhang-style remark):
  - *Equal leading coefficients* a_i = a: two primes differ by b_j − b_i, a bounded constant. Differences compose, so any pair gives the target: bounded gaps, even among primes in one residue class mod a.
  - *Unequal coefficients:* two primes p = a_i x + b_i and p′ = a_j x + b_j satisfy a_i p′ − a_j p = a_i b_j − a_j b_i. So one gets infinitely many prime pairs satisfying *some* relation from a fixed finite list of relations α p′ − β p = γ. It is a true statement, roughly "bounded ratio with bounded error", but it does not compress: which relation holds is not known, and the relations share no common form.
  - *Ours,* p′ = d·p + 1 with d bounded: also linear, but not closed under composition. The graph of forms related this way is triangle-free, so the guaranteed primes can always avoid it. (Hardy and Littlewood's own Partitio Numerorum III reportedly includes conjectures in that cell and in the upper-right one; in their own usage "Hardy–Littlewood" was not restricted to linear forms. Not checked against the paper.)

**If we ever extended to higher degree: "parametric Bateman–Horn".** The skeleton of §1 carries over unchanged:
- the count R(n);
- the singular series built from ν_ℓ(n);
- the main term ∫ dt / ∏ log f_i(t, n), which absorbs Bateman–Horn's 1/∏ deg f_i automatically, since log f_i ≈ deg f_i · log t;
- the AL, AA and positivity strengths.

Three things change, and the third is a change in kind.

1. **Primitivity becomes "no fixed prime divisor".** At degree ≥ 2 a form can have content 1 and still be always even, as x² + x + 2 is. The Bateman–Horn normalisation is: irreducible, positive leading coefficient, no fixed prime divisor. Positivity of 𝔖 covers the third condition, as it covered primitivity here.
2. **The window is no longer linear in n.** For n = p + m² the natural range is m ≤ √n. In general x must scale as a power of n that keeps the forms comparable, which means weighted homogeneity in (x, n). A mixed system, with one form linear in x and another quadratic, may have no single natural scaling, and choosing one becomes part of the hypothesis.
3. **Global obstructions appear: positivity of 𝔖 no longer suffices.** A polynomial irreducible in Z[x, n] can factor at particular n. If n = k², then n − m² = (k − m)(k + m), which is prime for at most one m; this is why n = p + m² excludes squares. The singular series is local and cannot see this. A parametric Bateman–Horn therefore needs an extra clause, restricting to n at which every f_i(·, n) is irreducible over Q. By Hilbert irreducibility the excluded n are sparse and lie in finitely many algebraic families, but they must be excluded explicitly.

**This is a second reason to stop at degree 1.** Linear forms never factor, so in (PHL) every obstruction is local and the singular series is the whole story. That makes the linear case not just the convenient one but the natural one: it is where the parametric hypothesis needs no global clause. *(Points 1–3 are standard; the square-n example is the only one checked by hand.)*

**Deliberately excluded: growing coefficients.** Letting a_i, b_i or c_i grow with n is where uniformity conjectures fail (§4.3). (PHL) fixes them. The project's cofactors d range over a fixed finite set, so this costs nothing.

---

## 3. The project's hypotheses as instances

Each row is a *specification* in the sense of `arithmetic-of-density.md` §3.5.3: one system, or a short disjunction, per residue class of n mod 12, and a window.

| hypothesis | invariant | where stated | system per class | window |
|---|---|---|---|---|
| **(BCG-AL), (BCG-AA)** | μ\* | `arithmetic-of-density.md` §3.5.3 | {q, dq + 1, (n − dq − 1)/F}, with (F, d) from the ceiling table §3.3.5: F = 1 at even n, 2 at n ≡ 1, 3, 5, 7, 9, 4 at n ≡ 11; d ∈ {2, 4, 6} by class | around the class balance point x\*, of width ε |
| **(BCG_{1/5})** | μ\* (the note's Θ(n²) theorem) | `mu-theta-n2-note.md` | {q, dq + 1, n − dq − 1} at even n, {q, dq + 1, (n − dq − 1)/2} at odd n; any d ∈ {2, 4, 6, 12} | c, r ≥ n/5 |
| **cyc cells** | μ\*_cyc | `threshold-beyond-mu.md` §1.6, Proposition L | the same three forms, with (k, d) = (1, 2) or (1, 6) at even n, and (2, 2), (2, 4), (2, 6), (2, 12) at odd n by class | the cyc balance point u = √k·α |
| **k = d cells** | the efficiency-1 reading | `threshold-beyond-mu.md` (the cells read at k = d) | the same three forms with k = d | as there |

**Three side conditions recur.**
- **Coherence**, r ∤ c − 1. It fails for at most O(1) values of x per n, so it does not affect (PHL⁺) at all.
- **c ≠ r**, which is the same kind of finite exclusion.
- **The window.** It is a fixed interval in x/n, as (PHL) requires.

**The local analysis is the same computation everywhere.** For each row, 𝔖_Ψ(n) > 0 exactly at the classes and cells the notes list. Only ℓ = 2 and ℓ = 3 ever obstruct, and they act through n mod 12 (`bcp-to-floor.md` §3; `arithmetic-of-density.md` §3.3). In (PHL) language: the singular series of every system in the table is bounded below uniformly in n on its admissible classes, which `bcp-to-floor.md` §9b proves for the μ\* cells.

**So one hypothesis, (PHL⁺) for the finitely many systems above, implies every conditional result in the project in the matching quantifier.** The variants differ only in which finite table they need, and a write-up can cite (PHL) once with the table as an appendix.

---

## 4. Why (PHL) is believable, and where its limits are

### 4.0 Fixed systems versus parametric ones *(moved from `arithmetic-of-density.md` §3.5.1)*

*Fixed-system* problems take polynomials f₁, …, f_k and ask how often they are simultaneously prime as x → ∞. Twin primes is the model and Bateman–Horn the general asymptotic, π_f(X) ~ (1/D)·𝔖(f)·∫₂^X dt/(log t)^k. *Parametric* problems fix a target n and ask for representations of n. Binary Goldbach is the model, with Hardy–Littlewood's r(n) ~ 2C₂·∏_{p | n, p > 2} (p − 1)/(p − 2)·n/log²n. (PHL) is the general form of the second tradition, restricted to linear forms.

| what Bateman–Horn gives for our systems | applies? | why |
|---|---|---|
| classification of local obstructions | **yes** | the singular series is computed from roots mod ℓ, and n enters only as a residue |
| positivity of 𝔖(n) | **yes** | same reason |
| the asymptotic count of representations | **no** | at fixed n there is no growing variable |
| existence for all large n | **no** | a statement about the whole family, which no fixed-system conjecture addresses |

**Ternary versus binary.** Ternary Goldbach has two free variables and is a theorem (Vinogradov; Helfgott for all odd n > 5): the minor arcs can be controlled. Binary Goldbach has one and is open. Our systems have one free variable with three conditions, so per cell they demand strictly more than binary Goldbach, and with the side conditions dropped they imply it (and Lemoine at odd n).

### 4.1 Heuristics

**The probabilistic model.** The Cramér model, corrected for local obstructions, which is Granville's refinement, predicts P_Ψ(n) exactly. The singular series is the correction. For linear forms with fixed coefficients this model has never been seen to fail in any range where it has been tested.

**Size.** P_Ψ(n) ≍ 𝔖_Ψ(n)·n/(log n)^k. For our three-form systems that is n/(log n)³, which grows, so a single exception at large n would need a coincidence of size n/(log n)³ against the model.

**Numerics.** `arithmetic-of-density.md` §3.7 finds representations for the μ\* cells at every n tested (a sieve, to 10⁶), and §3.8 compares the representation *counts* with the singular-series prediction. `bcp-to-floor.md` §7 checks the circle-method windows. The precise ranges and agreement are as stated there, not restated here.

### 4.2 Proven neighbours

**Two free variables suffice.** Green and Tao, *Linear equations in primes* (Ann. of Math. 171 (2010)), prove the Hardy–Littlewood asymptotic for any system of affine-linear forms in several variables, provided no two forms are affinely related; this excludes the "binary" cases such as twin primes and Goldbach. Combined with Green–Tao–Ziegler's inverse theorem, the result is unconditional. With one free variable, every system in §3 is of the excluded kind. **So (PHL) is precisely the one-variable remainder of a theorem.**

**Almost all n, for two forms.** Every system with a single prime in each of two forms, x and n − x, is settled for almost all n:
- Estermann (1938): all but O(X/(log X)^A) even n ≤ X are sums of two primes.
- Montgomery–Vaughan (1975): a power saving, O(X^{1−δ}).
- The current record is around X^{0.709} (Zhao, 2025 preprint) or X^{0.72} (Pintz).

This is (PHL-AA) for the Goldbach system, and the AA form of Lemoine follows the same way.

**Restricted primes.** The binary Goldbach almost-all theorem extends to well-distributed subsets of the primes:
- P. Xi (arXiv:1206.2148) proves that if a set of primes A up to x is well distributed in the Siegel–Walfisz sense to moduli q ≤ (log x)^c for every c, then A + A contains almost all even numbers.
- A later density version (arXiv:2405.18576) needs only relative density at least δ in every reduced residue class; it also shows that relative density alone, even 1 − ε, is not enough, the analogue of `bcp-to-floor.md` §6.

**This is the same mechanism as `bcp-to-floor.md`:** there, the set is S_D, the primes dQ + 1, and (BH-SW) is exactly the Siegel–Walfisz-quality distribution these theorems assume (§5).

### 4.3 Where uniformity fails, and why (PHL) stays clear of it

**Maier and Friedlander–Granville.** Maier showed that primes are irregular in some short intervals (x, x + (log x)^A). Friedlander and Granville (Ann. of Math. 1989; Compositio 1992) adapted the method to progressions:
- For every A there are large x and progressions a mod q with (a, q) = 1 and q ≤ x/(log x)^A whose prime count differs from π(x)/φ(q) by a constant factor.
- The sum over moduli q < x/log^N x of the discrepancies is ≫ x, disproving conjectures of Elliott–Halberstam and of Montgomery in their strongest forms.

So *uniform* Hardy–Littlewood-type statements are false once the modulus, or a coefficient, may grow almost as large as x, or the interval may shrink to polylogarithmic length.

**(PHL) avoids both failure modes, so these theorems do not refute it.** They do not imply it either: they show only that uniformity has to be *hypothesised*, never inherited. That is why (BCG-AL) cannot be deduced from any fixed system, however strong.
- **Coefficients are fixed.** n enters only as the constant term of one form, and the singular series sees n only through residues mod small primes. No modulus grows.
- **The window has linear length.** x ranges over [αn, βn], not over an interval of length (log n)^A.
- **(BH-SW) is equally safe.** It asks for uniformity in progressions only to polylogarithmic moduli, q ≤ (log t)^B, where Siegel–Walfisz already gives it for primes alone. `bcp-to-floor.md` §1, remark (i), makes the same point.

**The remaining doubt is the AL quantifier, not the asymptotic.** A single exceptional n would contradict the model by a large factor, which is why the AL form is believed. But no technique gives control at *every* n, for the same parity-barrier reason as binary Goldbach. Hardy–Littlewood's own Goldbach conjecture is of exactly this AL form.

### 4.4 Difficulty, placed precisely

- **(PHL-AA) for a two-form system** (one form n-free, one involving n) is a theorem.
- **(PHL-AA) for our three-form systems** is equivalent in difficulty to Bateman–Horn with Siegel–Walfisz uniformity for the n-free pair {q, dq + 1} (§5). That is twin-prime-hard: the Sophie Germain pair is an instance.
- **(PHL-AL)** for any system containing two forms is at least as hard as binary Goldbach, Lemoine, or the matching prime-pair conjecture.

The (BCG) systems combine a Goldbach-type split with a Sophie Germain pair on the same variable, so they are harder than either alone (`arithmetic-of-density.md` §3.5.4). Bounded-gap technology does not help, because it cannot designate which form is prime (`arithmetic-of-density.md`, the Zhang-style box near the cofactor table).

---

## 5. How the proof of `bcp-to-floor.md` extends

`bcp-to-floor.md` proves: (BH-SW) for the four pairs {Q, dQ + 1} ⟹ (BCG-AA) for the μ\* table. Read through (PHL), its argument proves the following, and nothing in it is specific to the μ\* table.

> **Principle (conditional transfer, argued here, not re-proved).** Let Φ be a fixed system of affine-linear forms in x alone with fixed coefficients (the n-free part), and let ψ(x, n) = (n − a x − c)/F be one further form, with a, c and F fixed. Suppose:
> 1. the set S = {a x + c : x ≥ 1, every φ ∈ Φ prime at x} satisfies Bateman–Horn with Siegel–Walfisz uniformity: for every A and B, uniformly for q ≤ (log t)^B, its counts in residue classes mod q follow the Bateman–Horn local proportions, with relative error (log t)^{−A};
> 2. the window is a fixed interval of positive length;
> 3. the singular series of Φ ∪ {ψ} is bounded below uniformly on its admissible classes of n.
>
> Then **(PHL-AA) holds for Φ ∪ {ψ}**: for all but O_A(X/(log X)^A) of the n ≤ X in the admissible classes, the representation count is (1 + o(1)) times the prediction.

**Why the proof carries over.**
- **Minor arcs** (`bcp-to-floor.md` §4.1) use only the cardinality of S in the window and the Vinogradov estimate for the prime variable in ψ (§9a). Neither depends on which fixed system defines S.
- **Major arcs** (§4.2) use exactly hypothesis 1: S's main term at rationals with small denominators, through the Fourier coefficients of its Bateman–Horn local measure, whose Ramanujan-sum decay is what makes the singular series converge. That property comes from the measure being a Bateman–Horn local measure of *some* fixed linear system, not from the specific forms.
- **The singular-series lower bound** (§9b) is a finite local computation for each system. This is hypothesis 3. It has to be redone for each new table, and only ℓ that divide some coefficient can obstruct.
- **The deterministic reduction** (§2) is where the specific group construction enters. It is separate from the analytic part. `threshold-beyond-mu.md` Proposition L has already reused §§4 and 9b "verbatim" for the cyc cells, which is one instance of this Principle.

**What the Principle does not give.**
- **No AL.** The circle method's exceptional set is intrinsic to the method, as in Montgomery–Vaughan.
- **Nothing without hypothesis 1.** `bcp-to-floor.md` §6 shows a bare cardinality bound for S cannot feed the major arcs: there are sets of the right size for which almost all n are unrepresentable.

**What to check before relying on the Principle in general.** `bcp-to-floor.md` §§4 and 9a–c are written for F ∈ {1, 2, 4} and d ∈ {2, 4, 6, 12}. The Principle claims the same steps work for any fixed coefficients. The places where coefficients enter are the dilation lemma (§9a) and the completion at non-squarefree q (§9b). Both look coefficient-agnostic on reading, but neither has been worked through in general.

---

## 6. What changes in the other notes

- **`arithmetic-of-density.md` §3.5** keeps its statements of (BCG-AL) and (BCG-AA) and its fixed/parametric discussion. A pointer there says they are (PHL⁺) for the μ\* table, with the general discussion here.
- **`bcp-to-floor.md`** gains §10, which states the Principle of §5 with its scope and notes Proposition L as an instance.
- **The other hypotheses in §3** keep their names. (BCG_{1/5}) and the cyc cells are (PHL⁺) for their own tables. Under (BH-SW) for the same four pairs, the Principle gives their AA forms; `threshold-beyond-mu.md` already does this for the cyc cells.

---

## 7. Literature checked (web, 2026-12-12)

- **B. Green, T. Tao,** *Linear equations in primes*, Ann. of Math. 171 (2010) 1753–1850; arXiv:math/0606088. The asymptotic for non-degenerate systems; binary cases excluded explicitly.
- **J. Friedlander, A. Granville,** *Limitations to the equi-distribution of primes I*, Ann. of Math. 129 (1989); *III*, Compositio Math. 81 (1992) 19–32. The uniformity failures of §4.3.
- **A. Granville, K. Soundararajan,** *An uncertainty principle for arithmetic sequences*, arXiv:math/0406018. Background for Maier-type irregularities.
- **H. L. Montgomery, R. C. Vaughan** (1975), the Goldbach exceptional set; surveyed by Bhowmik–Grimmelt (2026). Recent bounds: Zhao (2025 preprint), Pintz. *arXiv identifiers for these three not recorded here; look them up before citing.*
- **P. Xi,** *Sumsets in primes containing almost all even positive integers*, arXiv:1206.2148. Siegel–Walfisz-distributed subsets of primes; the closest published analogue of §5.
- *Density versions of the binary Goldbach problem*, arXiv:2405.18576. Relative-density version.
- **Almost-twin-prime variant** of the Goldbach exceptional set: arXiv:2207.08805.

None of these were read in full. The statements above are from their abstracts and introductions.

---

## 8. For a number theorist: what to check first

1. **Name.** Does (PHL) as stated in §1 already have a standard name and statement? It is close to how Hardy and Littlewood themselves stated Goldbach-type conjectures, but we did not find a modern reference stating exactly this one-variable parametric linear form.
2. **Friedlander–Granville.** Is fixing the coefficients and using linear-length windows enough to stay clear of every known counterexample to uniform Hardy–Littlewood? §4.3 argues yes.
3. **The Principle of §5.** Does the circle-method transfer hold for arbitrary fixed coefficients, and is it already in the literature for systems (as opposed to the sumset A + A of Xi and of arXiv:2405.18576)?
4. **The AA strength.** Can the exceptional set in the Principle be made a power saving, as in Montgomery–Vaughan? `bcp-to-floor.md` claims only O(X/(log X)^A).
