# The arithmetic of the density ladder

> **Status of the computed range: two contiguous tables, agreeing wherever they overlap, and B = μ\* at every row by theorem.** `mu_ladder_exact.py` (menu + S6/S11 scored exactly, certified above C(n,2)/25 by Theorem E.5 and `ladder-completeness.md` Proposition 1) is **complete over [6, 10⁶]**: all **921,265** eligible n — composite, non-prime-power — with **no uncertified row**. `mu_exact.py`'s exhaustive search, the arbiter, is **complete over [6, 10⁵]** — all **90,299** rows, contiguous, no gaps, 0 uncertified. The two agree on the integer `mu_bound` at every common n (`validate_table_v3.py --baseline`: ALL equal, 0 higher, 0 lower; the witnesses that differ are ties). Since every row clears 1/25 — the minimum is **175813/3804661 = 0.046210 at n = 2759**, and the only other value below 0.05 anywhere is 0.048039 at n = 2183 — Corollary E.6 makes every value μ\*(n), not a bound on it: **μ\* is known exactly at every composite non-prime-power n ≤ 10⁶.** The R1 battery passes on both (27 PASS / 0 FAIL). Further extension is **discretionary**. *The prefix/tail discipline is dormant rather than retired:* it applies again the moment an extension fills higher n from a worklist. **Measured figures in these documents are scoped to the 921,265-row range [6, 10⁶] unless a narrower range is named beside them.**
>
> **The two populations have merged.** n = **2759** — the ladder's argmin, once the single row above the contiguous frontier — now sits well inside it, so the file floor and the contiguous floor are the same number: **δ ≥ 175813/3804661 = 0.046209898…, attained at n = 2759**, with n = 2183 at 0.048039 next and **39 rows at or below 1/16, none below 1/25**. `converse_check.py` and `validate_table_v3.py` still scope aggregates to the prefix and report any tail separately, which costs nothing while the two coincide and is what makes the next extension safe.
>

*Supplement to `orbital-evasiveness-notes.md` and `enumeration-proof.md` (whose remaining proof gaps are inventoried in `pending-checks.md` — "The enumeration-proof gap inventory" — seven items, none touching the per-n results used here). Where those two ask what μ\*(n) is and prove that the enumeration computes it, this one asks **which arithmetic conditions on n control the answer**, sets up the Hardy–Littlewood and Bateman–Horn machinery that governs them, and checks the predictions against the computed table. The shape space is the one set out in `enumeration-proof.md` Part 0 and implemented in `mu_enumerate_v3.py`, so **μ\*(n) ≤ B_safe(n)** — and, wherever δ(n) > 1/25, **μ\*(n) = B_safe(n) = B_refined(n)** by Part E‴, which covers every n this document's ladder reaches. Measured figures below name the range they were taken over (provenance banner in §2.0); within [6, 10⁶] every tabulated value is μ\*(n) by Corollary E.6.*

**Status labels as in the other documents.** *Verified* — an independent computation agreed. *Sound* — argued and read, no independent computation. *Heuristic* — a singular-series prediction, i.e. conditional on Hardy–Littlewood or Bateman–Horn.

**Which hypothesis each constant depends on.** Every ceiling in this document is what row 1 of `orbital-evasiveness-notes.md` Appendix C (the variation table) relaxes: the six constants come from the **shifted-prime condition**, which is Oliver's chain and not solvability, while the existence of a full-density block — the thing being optimised — comes from **2-homogeneity at k = 2** and not from the chain. Relaxing the chain collapses the six constants to two (`solvable-relaxation.md`); raising k removes the block instead. The two are independent, and no constant here survives the first relaxation unchanged.

**Prime powers are kept, not excluded.** At n = p^a the group AGL(1, n) is 2-transitive, so μ\*(n) = C(n,2) and δ(n) = 1 — the maximum. That is the trivial case of the framework rather than an exception to it, and it is S1 in the census. Tables and scans skip prime powers because the answer is already known, in the way one might skip n = 1 in a factorisation routine; nothing here treats μ\* as undefined there. "Composite non-prime-power n" in the floor statements means *the cases still to be determined*, not *the cases where μ\* exists*.

---

## 1. The thesis, in one page

The framework has **two arithmetic engines**, and they are of different kinds.

> **The multiplicative engine, in closed form.** A single **fused class** — F blocks of size c with n = F·c, c a prime power and F > 1 — achieves density **1/F**, and after the entangled-generator correction F is an arbitrary integer, carried by the cyclic layer. So the shape is available at **every n that is not a prime power** (take c = Q(n), the largest prime-power divisor, and F = n/Q(n) > 1), with no condition on ω(n) at all. Optimising over c gives an identity rather than a bound:
>
> **δ_S2(n) = (Q(n) − 1)/(n − 1)** for every non-prime-power n.
>
> It is the only structure that breaks density 1/4, and it *wins* only when the cofactor n/Q(n) is small — which is where the density-zero statement of §6.5 comes from, not from any bound on the number of prime factors.
>
> **The additive engine.** k unfused parts, balanced, achieve density **1/k²** and no more. Two parts need n = c + r with c a prime power and r a prime; three parts need n = 2c + r. These are Hardy–Littlewood conditions, and they carry all the number theory.

Everything else in this document elaborates that split. Five consequences set the agenda:

1. **The density ladder's thresholds are the engine caps, not artefacts.** 1/2 and 1/3 are fused-class values at F = 2 and F = 3; **1/4 is the two-part cap; 1/9 is the three-part cap; 1/16 is the four-part cap.** The thresholds that appear throughout the other two documents — δ₀^even = 1/4, Theorem E.1's 1/9, Corollary F.3's 1/16 — are all the same quantity read at different k.
2. **The parity asymmetry is multiplicative in origin, not additive.** Even n has 2 | n, so F = 2 is available whenever n/2 is a prime power, giving density 1/2. Odd n has F ≥ 3, capping the multiplicative engine at 1/3; and its two-part route needs the *even* part to be a power of 2, which is scarce. So odd n loses on both engines at once — and the loss is a matter of caps, not of representation counts: both parametric systems supply ~n/log³n representations where they are soluble at all (§§3.1–3.3).
3. **The ceiling splits by residue class mod 12, for both parities.** The local obstructions at ℓ = 2 and ℓ = 3 split it mod 12 — and those are the only two moduli that can obstruct, because each system is three linear polynomials so ω(ℓ) ≤ 3 < ℓ for ℓ ≥ 5. **Six distinct constants result**, from 1/4 down to 7 − 4√3 = 0.07180 (§3.3). *Nothing finer than mod 12 appears: which fusion rung is reachable is a separate question, but at F = 2 it depends on n only mod 4 and at F = 4 its mod-8 condition is constant on the mod-12 class (§3.3.4).*
4. **One global floor covers everything, over exactly the domain where the multiplicative engine exists.** Conjecturally **δ(n) ≥ 1/25 for every composite non-prime-power n** — the excluded values being precisely those with no S2 reading at all, by item 1's identity, so the domain is structural rather than stipulated — and below 10⁶ this is **verified unconditionally** by the four-family ladder (§5). *Current run (corrected scoring, complete to 10⁶): floor **0.04621 at n = 2759**, with no entry below 1/25 anywhere.* The bound is a lower bound at every step, so it needs nothing from the table. The extremal residue is **n ≡ 11 (mod 12)** (§3.3), which is where the search has landed at every stage.
5. **The multiplicative engine covers a density-zero set, so asymptotically the additive engine is everything.** The engine *exists* at every non-prime-power n (item 1's identity), so what thins is not its availability but its value: δ_S2 ≥ δ₀ demands Q(n) ≥ δ₀n, and a bounded cofactor times the prime powers is a density-zero set. So the asymptotic behaviour of μ\* is governed entirely by the Hardy–Littlewood side, and the observed density floor should be expected to drift downward as the fused family's reach recedes.

---

## 2. The configurations, and the two engines

*The companion `enumeration-proof.md` classifies which configurations an Oliver group can realise and proves that classification; this document is about how they behave arithmetically. Its Part 0 carries the **configuration census**, reproduced below so that both documents can be read on their own.*

> **One computed instance of each live shape**, from the current table (**⟦REQUOTE-ON-EXTENSION⟧** — first instances are small-n and in practice stable), so that every row below can be checked against a concrete configuration. The starred part is the foreign block.
>
> | shape | first instance | witness | B(n) | δ |
> |---|---|---|---|---|
> | S1 | every prime power | n = c, AGL(1, n) | C(n,2) | 1 |
> | S2 | n = 6 | `p=3 q=2: 2x3` | 6 | 0.400000 |
> | S3 | n = 30 | `p=13 q=2: 1x17* + 1x13` | 78 | 0.179310 |
> | S4 | — | no winner in the computed range | — | — |
> | S5 | n = 475 | `p=109 q=2: 1x257* + 2x109` | 11772 | 0.104570 |
> | S7 at F = 2 | n = 99 | `p=23 q=13: 1x53* + 2x23` | 506 | 0.104308 |
> | S7 at F ≥ 3 | n = 143 | `p=2 q=23: 3x32 + 1x47*` | 1081 | 0.106471 |
>
> S6 has no instance in the computed range, and S4 none either — the fused rung beats it at every c. The pair to compare is **S5 against S7 at F = 2**: both are `2×c + r*`, distinguished only by the top prime. The twist is full at either q, so the two differ only in foreign efficiency, and S5's forced q = 2 makes it the dominated reading at odd q.

> **The census is duplicated on purpose.** A split — structure there, behaviour here — would force a reader to join two tables across two files mentally, which is worse than the drift risk. So the duplication is deliberate and the drift risk is handled mechanically instead: `check_doc_figures.py --pass census` cross-checks every S-row between the two documents and reports any that is missing or reworded. **S-numbers are append-only.** A new shape gets the next number and a row in both files; nothing is ever renumbered, because the S-numbers are the key the documents are joined by.

### 2.0 The census

> **Frontier.** The table is **complete over all 921,265 eligible n — composite, non-prime-power — in [6, 10⁶]**: no gaps and no worklist-driven tail, so every aggregate below is a genuine range aggregate rather than a prefix statistic. *The prefix/tail discipline stays live as a method, not as a caveat on these numbers:* an extension that fills higher n from a worklist re-creates a biased tail (the worklist selects by low score), and aggregates would then have to be requoted over the contiguous part only. Any figure quoted after such an extension needs its range restated.
>
> **Provenance of every measured figure in this document.** Structural columns, closed forms and asymptotic verdicts are stable and can be read as stated. **Winner counts, percentages and per-shape medians are not** — they are measurements of the current table over its **contiguous range** [6, 10⁶], they move with every extension, and they are what `validate_table_v3.py` prints back for copying. Two gotchas govern them. **A count taken over the whole CSV is not a count over the range** whenever the CSV carries a worklist tail: such rows are selected by low ladder score, so they skew every share (on the 2,600-frontier table they held 4 of the 20 three-part winners and 21 of the 71 F = 4 ones). The current tables have no tail. And **the winner column is sensitive to the SAFE cap**, which is not shape-neutral: crediting a fused class F·C(c,2) regardless of its twist inflates fused shapes specifically and can empty a census row that a tightened cap restores.

| # | shape | engine | winners (contiguous range) | asymptotic verdict: **exists** / **wins** | where |
|---|---|---|---|---|---|
| **S1** | one matching block, no copies | — | every prime power | **exists → 0**; **wins → 0**, the same set. Prime powers up to N number π(N) + O(√N) = O(N/log N), and where the shape exists it wins outright at δ = 1 | §2.1, §4.1 |
| **S2** | fused matching class, n = F·c with **F > 1** | multiplicative | **124,502** (13.5%) | **exists = 1**; **wins → 0** — the two limits come apart completely here. It exists at every non-prime-power n (F is an arbitrary integer), with δ_S2 = (Q(n) − 1)/(n − 1); it wins only where the cofactor n/Q(n) is small | §2.1, §4.1 |
| **S3** | matching + outside, n = c + r\* | additive | **373,661** (40.6%) | **exists → all even n *plus a positive proportion of odd n***; **wins → all six even classes**. All even n conjecturally, and at odd n the shape survives with c = 2^a, giving n = 2^a + r\* — which Romanov puts at positive lower density and Erdős's covering congruences keep bounded away from all of odd n. So this is the one row where existence strictly exceeds winning by a positive density rather than by a rate: the odd instances exist but are almost never good enough near the balance point to win, and even on the even side existence converges faster than winning | §3.1, §4.3 |
| **S4** | two matching + outside, n = 2c + r\* | additive | **0** — empty on the completed table; the v4 baseline's 16 all migrated to the fused two-part rung | **exists → 12/24** (all odd n); **wins → 0**. The cyclic-layer fused rung beats it at **every** c, since 2·C(c,2) > C(c,2) with no congruence in play (§3.2.3), so it is dominated inside the three-part family as well as outside it. **The widest existence/winning gap in the census**: available at essentially every odd n and beaten everywhere | §3.2 |
| **S5** | **top-layer**-fused matching + outside; forces q = 2, hence η = 1/u | hybrid | **2,012** (0.2%) | **exists → 12/24** (all odd n — q = 2 fusion is always available, just usually at a useless η); **wins → 0**. An escape: winning needs η = 1/u with u small, i.e. r = 2^a·u + 1, which is O(log n) candidates per n and so O(n/log n) values. *The share falls in **bursts**, not monotonically, and a decline test applied to it will fire spuriously: one usable r serves a window of n proportional to r, so a single prime such as r = 12289 = 3·2¹² + 1 supplies a run of consecutive winners (108 of the 129 S5 winners on the exact table [6, 10⁵], all inside n ∈ [19451, 27383]) and the share then sits flat until it is exhausted. The limit is 0 as a liminf-and-Cesàro statement; the sequence of shares is not decreasing* | §3.3, §4.3 |
| **S6** | two outside blocks | additive | **0** | **exists → 12/24** (every even n with a Goldbach representation); **wins → 0**, and not from scarcity: the shared top prime fixes the share away from balance, so the ceiling is 1/9 (m = (1,2)), reached only on the exponential family 2·3^a + 1, 4·3^a + 1 (n = 20, 56, 4376), and the plentiful families cap at 1/16 where S3 reaches 1/4 | §4.2 |
| **S7** | **middle**-layer-fused matching + outside; **F = 2 is the odd-n fused rung B** | hybrid | **306,544** at F = 2 (33.3%); **68,927** at F = 3; **44,802** at F = 4; **814** at F = 6; 2 at F = 8; 1 at F = 5 | **F = 2: exists → all odd n**; **wins → five of the six odd classes**, n ≡ 1, 3, 5, 7, 9 (mod 12), whose class ceiling it attains. At n ≡ 11 (mod 12) the ceiling belongs to F = 4, so F = 2 does not win there even though it attains the three-part family's own best. **F ≥ 3: exists → every n; wins → one odd class at F = 4** (n ≡ 11 (mod 12)) **and two even classes at F = 3** (n ≡ 2, 8 (mod 12), where it ties with S3). Two regimes, split by the parity of F — and the odd-F regime splits again by the parity of **n**. At **odd F and odd n** the shape n = F·c + r needs F·c even, hence c = 2^a: O(log n) block sizes per n, a genuine escape reaching O(n/log n) values, and it wins nowhere. At **odd F and even n**, c is an ordinary odd prime, the supply is a full Hardy–Littlewood system, and the escape reasoning does not apply. There F = 3 loses at the unobstructed even classes, where S3's cap 1/4 beats 0.13397 — but at **n ≡ 2, 8 (mod 12)**, where the ℓ = 3 obstruction cuts S3 to η = 1/3, **cap₃(1) = cap₁(1/3) = 0.13397 exactly**, so F = 3 at full efficiency is a **co-winner of those two classes** and its winning share is a positive proportion of all n rather than 0. Odd F ≥ 5 is excluded at even n too, by cap₅(1) = 0.09549 < 0.13397. At **even F** there is no restriction at either parity: at odd n, F·c is automatically even and c ranges over all prime powers, so the supply is a full Hardy–Littlewood system. **F = 4 attains the class ceiling at n ≡ 11 (mod 12)** (§3.3.5), where it beats every F = 2 rung because 4c ≡ 4 rather than 6 (mod 8) pins r and removes the 2-adic cut on the foreign efficiency | §3.2, §3.3.5, §4.3 |
| **S8** | bottom-layer-fused matching | — | never | never exists (Lemma D1), so no asymptotics | — |
| **S9** | fused outside block, any layer | — | 0 | **exists → positive** (buildable whenever n = F·r admits the permuter); **wins → 0**. Lemma D2 caps any configuration containing one at n^{3/2}/2, so its density is O(n^{−1/2}) → 0 and it is beaten wherever δ(n) ≫ n^{−1/2} | §4.4 |
| **S10** | outside block with r = q, any F | — | never | never exists at any F — the twist is forced into the cyclic layer beside the translations, hence trivial, so the orbit is worth only \|O\| (`enumeration-proof.md` Part D2, Lemma D2q) | — |
| **S11** | one matching class + **two** outside blocks, n = c + r₁\* + r₂\* | hybrid, two foreign | **0** | **exists → thin** (both r_j − 1 = k_j·q^{e_j} at a common q with k_j ≤ 12); **wins → 0**: it caps at **1/16**, attained only at (η₁, η₂) = (1, ½) with r₂ = 2r₁ − 1, below every class ceiling. Together with S6 it is the only live shape outside `ladder_verify.py`'s menu, which is why it is named — a ladder shortfall above 1/25 has to be one of the two | `ladder-completeness.md` §3 |
| **S12** | two matching classes of **distinct** block size, same p | multiplicative | **0** | **exists**, **wins → 0** and never at δ > 1/25: the merged fused class of F = F₁p^{a−b} + F₂ blocks of size p^b dominates term by term and is admissible above the floor. It is a shape, not a family of its own | `ladder-completeness.md` §2 |

> **The verdict column reports two different limits, and they can differ sharply.** **Exists** is the proportion of n at which *some* admissible configuration of the shape can be built. **Wins** is the proportion at which one attains B(n). For S1, S2 and S6 the two coincide because the shape is rare and dominant where it occurs; for S8 and S10 both are zero by theorem, and for S9 existence is positive while winning is zero. For the odd-n family they diverge: S4, S5 and S7 at F = 2 all exist at essentially every odd n, and which of them wins is decided by the ceiling comparison of §3.3, so their winning shares partition the odd classes while their existence shares all equal 1/2. Even where the two limits agree, existence converges faster — a representation becomes available well before it becomes good enough near the balance point to beat everything else.
>
> **The winning shares sum to 1; the existence shares do not, and are not even a partition.** Several shapes are simultaneously available at the same n — that is exactly what makes the ceiling comparison the substantive question — so the existence column double-counts by design. S3 is the case worth watching, since its existence is not confined to one parity: the odd-n instances n = 2^a + r\* are a positive proportion by Romanov, so S3 exists on strictly more than half of all n while winning on exactly half. Note also that the odd-n existence density here is not known to *converge*: Romanov gives a positive lower density and Erdős an upper bound below 1, with the limit itself unsettled, so the entry is a proportion bounded away from both ends rather than a value.

> **S4 and S7 at F = 2 are not co-carriers: the fused rung dominates.** Both realise the same family n = 2c + r, and the c mod 8 law that once split them between the two is void — a cyclic-layer fusion keeps the full twist at **every** c (§3.2.3), so 2·C(c,2) > C(c,2) with no congruence in play and S4 wins nowhere. **The fused rung here is S7 at F = 2, not S5.** S5 fuses by a *top-layer* involution, which keeps the full twist and obeys no congruence on c at all, but forces q = 2 and so is rationed by the foreign block instead — which is what makes it an escape rather than a carrier. The analysis is in §3.2.
>
> **What the winner column reports is sensitive to the SAFE cap.** Crediting a fused class F·C(c,2) regardless of its twist inflates fused shapes specifically — the one place SAFE's over-count is not shape-neutral — and under that scoring S4 vanishes from the census entirely. **Gotcha: tightening the cap by requiring the cyclic twist coprime to F_mid looks conservative and is not sound.** That coprimality is not a necessary condition — entangled generators realise the full twist at any F_mid (`entangled-generator-finding.md`) — so the tightened cap *undercounts* fused classes and resurrects S4 as an artifact. The flat cap F·C(c,2) is the correct one. Winner counts are measured over [6, 10⁶] under the flat cap; structural columns do not depend on the cap.

**The engine dichotomy is a simplification, and the hybrids are where the action is.** S1 and S2 are purely multiplicative and S3, S4, S6 purely additive, but **S5 and S7 are neither** — a fused class supplying the multiplicative factor F alongside a foreign block supplying the additive one. That is not a defect of the taxonomy; it is where the two interesting phenomena live. They are also the pair most easily confused with each other, since both fuse two equal c-blocks beside a foreign block and differ only in which layer holds the swap: S5 in the top layer, which forces q = 2 and caps its efficiency at η = 1/u, and S7 in the cyclic layer, which leaves q free and keeps the **full** twist (§3.2.3 — a cyclic-layer fusion costs nothing on the matching side). S7 at F = 2 therefore weakly dominates S5 at odd q, and the census bears it out (306,544 winners against 2,012).

### 2.1 The multiplicative engine: density 1/F

Let n = F·c with c a power of p and F a fusion count (F = F_mid·F_top, only F_top a q-power). The single fused class has intra-orbital F·C(c,2), within-class cross (F or F/2)·c² — F for odd F, F/2 for even F — and no other terms, so

> m\* = F·C(c,2) = F·c(c−1)/2, and **δ = m\*/C(n,2) = (c−1)/(Fc−1) → 1/F.**

Two things follow immediately. Since a fused class needs F ≥ 2, the engine cannot exceed **1/2**. And since F is an arbitrary integer carried by the cyclic layer, the shape needs only that n have *some* prime-power divisor c > 1 with n/c > 1 — that is, it is available at **every non-prime-power n**, with no condition on ω(n).

To maximise, take c to be **Q(n), the largest prime-power divisor** of n, and F = n/Q(n) — which is what makes δ_S2 an identity rather than a bound.

> *Verified over [6, 10⁶].* Over all **124,502** one-part winners, the predicted density 1/F agrees with the computed value to O(1/n), with no exceptions — |δ − 1/F|·n < 0.95 on every row, and every row matches the exact form (c−1)/(Fc−1). By F: 41,706 rows at F = 2 (median 0.5000), 28,814 at F = 3 (0.3333), 22,173 at F = 4 (0.2500), 18,048 at F = 5 (0.2000), **9,846** at F = 7 (0.1429); maxima 0.50000, 0.33333, 0.25000, 0.20000, 0.14286 against 1/F. The remaining **3,915** sit at F = 6 (7), 8 (40), 9 (67), 11 (2,100), 13 (1,700) and 17 (1) — F = 10 and F = 19 do not occur, and the only F that is not a prime power is 6, at the same seven n as before.

> *Verified over [6, 10⁶], with one correction the corrected shape space forces.* Of the 124,502 one-part winners, **124,495 have ω(n) = 2 and seven do not**, all of shape `6x p` (the five below 2,600 are n = 78, 222, 282, 894 and 1434) — the same seven at 10⁶ as at 159,027, so the F = 6 family does not grow. **The exceptions are exactly the composite-F fusions**: F = 6 is available only because F_mid need not be a prime power, and n = F·c then carries three prime factors. Under a shape space with F a q-power the statement "every one-part winner has ω(n) = 2" is a theorem — n = F·c with c a p-power has ω(n) ≤ 2 — so this is a place where the correction changes a structural claim and not only a count. Of the **288,726** values with ω(n) = 2, **124,495** are one-part winners and the other **164,231** do better with a split — but ω(n) = 2 is the wrong slice for that question, being neither necessary (the seven F = 6 winners) nor sufficient (98,870 of those 288,726 have n/Q(n) > 25 and could not clear 1/25 by fusion at all); §4.1 and §8 item 6 put it in terms of the cofactor n/Q(n).

**Why fusion is worth a factor of F.** F *unfused* equal parts of size c give min(C(c,2), c²) = C(c,2) ≈ n²/(2F²), density 1/F². Fusing them replaces the mutual capping by a single intra term F·C(c,2), density 1/F. So fusion buys exactly F, which is why reduction (R1) of the proof document — merge equal-size classes whenever the merged count is admissible, as a q-power in the top layer or, at any count, by an entangled generator in the cyclic one — is the single most valuable simplification in the search, and why the enumeration's winners are so often a single fused class.

**Terminology, since the next few sections depend on it.** A configuration is n = Σᵢ Fᵢcᵢ. Each summand is a **class**: Fᵢ blocks of size cᵢ, with cᵢ a prime power and **Fᵢ = F_mid,ᵢ·F_top,ᵢ** — only F_top a power of the top prime q, F_mid carried by the cyclic layer through an entangled generator, with no coprimality condition against the twists. So a fusion count is any integer, and composite F occurs (`6x p` at n = 78, 222, 282, 894 and 1434). A class is **unfused** when Fᵢ = 1 — a single block. The `parts` column of the table counts **classes**, not blocks, and Proposition F.1's k is that count, whether or not the classes are internally fused.

So fusion is an axis *within* a configuration rather than a separate kind of configuration, and the two engines above are a first approximation rather than a dichotomy. Mixed shapes are the norm rather than the exception: **423,102 of the 796,763 two-part winners (45.9% of the [6, 10⁶] table)** pair a fused class with an unfused foreign prime. The minimum over that range is n = 2759 at 0.046210, witness `2x653 + 1x1453*`, and the runner-up n = 2183 at 0.048039, witness `6x251 + 1x677*` — both a fused class plus a foreign prime; v4's minimum n = 1817 is 0.091483 in the exact table (`2x389 + 1x1039*`). (No winner anywhere in range has more than two parts.) Fusion carries a cost only through the layer that supplies it, and which layer that is decides everything: a **top-layer** factor F_top constrains q, since F_top must be a q-power and the foreign twist is then a q-power of the same q; a **cyclic-layer** factor F_mid constrains nothing on the top prime at all, leaving the foreign efficiency free. The witness at n = 1817, `1x1039* + 2x389` at q = 173, is the second kind — F = F_mid = 2 with q odd, which a q-power-only reading of the fusion count cannot produce.

### 2.2 The additive engine: density 1/k²

For k classes of sizes sᵢ = Fᵢcᵢ summing to n, the between-orbit classes sᵢsⱼ and the intra terms C(cᵢ,2) cap each other. Proposition F.1 of the proof document gives k < 1/√δ; read backwards,

> **k classes ⟹ δ < 1/k²**, and the bound is saturated by balanced *unfused* classes. Proposition F.2 refines it to k + (√2 − 1)f ≤ 1/√δ over f fused classes, so a fused class costs more budget than an unfused one — which is the same fact as fusion being worth a factor of F, seen from the other side.

> *Verified over [6, 10⁶], and tight.* Maximum observed density among two-part winners is **0.25000** to five places and **no two-part winner exceeds 1/4**, over all 796,763 of them; median 0.1707. The three-part half of this check has no population left to run on — the family is empty on the completed table (`enumeration-proof.md`'s census) — so the 1/9 bound for three parts is now a statement about a shape that exists and never wins, not a measured margin.

So the ladder of thresholds is one sequence: 1/4, 1/9, 1/16 at k = 2, 3, 4. The 1/9 above which Theorem E.1 settles the collapse, and the 1/16 above which Corollary F.3 gives k ≤ 3, are not independently chosen constants; they are the points at which the next part count becomes possible.

### 2.3 What the engines cover, and what that implies

**Density above 1/4 is a purely multiplicative phenomenon.** Only **S1 and S2** can exceed 1/4 — S1 trivially, at δ = 1 on the prime powers, and S2 by fusion. Every additive or hybrid shape has at least two classes, and Proposition F.2 caps k classes at 1/k², so everything at or below 1/4 is additive or hybrid and therefore Hardy–Littlewood-conditional.

**The two engines cover complementary sets in the sense that matters.** S1 needs n itself a prime power; S2 exists at every other n, but *exceeds 1/4* only at F ≤ 3, i.e. when n carries a prime-power divisor at cofactor at most 3. Both of those are conditions of density zero, and both count O(n/log n). S3, S4 and S7 at F = 2 need only that n admit a suitable split, which is conjecturally almost always; S5 needs a split *and* a foreign prime of the special form r = 2^a·u + 1, so it sits with the thin side despite being a hybrid. So the multiplicative side is where the density is high and the supply is thin, and the additive side is the reverse.

So the asymptotic picture is entirely §3's: **S3 for even n, and S7 at F = 2 for odd n** (the fused rung dominates S4 at every c, §3.2), at the ceilings of §3.3 — with S1 and S2 thinning exceptions (§4) and S6, S7 and the escapes contributing at densities §4 measures rather than assumes.

## 3. The additive engine (S3, S4, S5, S7 at F = 2): the arithmetic conditions, family by family

The additive families need simultaneous prime and prime-power values. The systems are *parametric* in n — see §3.5, which is where that distinction is drawn and where it matters — but their **local** analysis is the standard singular-series computation, and that is what §§3.1–3.3 use. Write the singular series for a system of polynomials f₁, …, f_k with product f as

> 𝔖(f₁,…,f_k) = ∏_p (1 − ω_f(p)/p)·(1 − 1/p)^{−k},  ω_f(p) = #{a mod p : f(a) ≡ 0}.

**How this section is organised, and why.** The section answers one question — *how much density can the additive engine extract at a given n, and what has to be true of n for it to do so* — and it answers it in three passes: first derive the ceiling, then ask what it takes to reach it, then check the derivation against data. The subsections are in that order rather than by family, because the same two quantities recur across every family and it is cheaper to introduce them once.

Those two quantities are worth naming up front, since almost everything below is a statement about one of them:

- **x = c/n**, the fraction of n sitting in a single matching block. Every family's density is a min of terms that grow and shrink in x, so each has an interior optimum — its **balance point x\*** — and the value there is the family's **ceiling**.
- **η**, a foreign block's **efficiency**: the fraction of its full 2-homogeneous capacity C(r,2) that its twist can actually reach. Because Lemma B′ confines that twist to a power of the single top prime q, η is a condition on the *factorisation of the shifted prime r − 1*. This is where the number theory enters, and it is the only place it does.

The pass structure:

- **§§3.1–3.2 derive the families and their ceilings.** §3.1 does even n, which needs two parts and reaches 1/4. §3.2 does odd n, which cannot split in two and so needs three — and where the same n admits three different readings depending on whether and how the two equal blocks are fused. Most of §3.2 is spent distinguishing those readings, because they score differently and are easily conflated.
- **§3.3 turns the ceilings into a table indexed by n.** Which ceiling applies at a given n is decided by which local obstructions bite — a condition **mod 12**, from ℓ = 2 and ℓ = 3, and no other prime can obstruct. That gives **six constants**, of which the smallest — 7 − 4√3 = 0.071797, at n ≡ 11 (mod 12) — is the number §5's floor is stated against.
- **§3.4 checks that the balance point is not a cheat.** The ceilings are attained only near x\*, so the count that matters is of representations in a *window*. If that window shrank with n these would all become short-interval problems and be out of reach. It does not; the window has fixed relative width.
- **§§3.5–3.6 say what is actually being assumed.** §3.5 draws the distinction the rest of the section relies on — these are *parametric* Goldbach-type systems, not fixed Bateman–Horn ones — and states **Hypothesis (BCG)**, the single hypothesis everything conditional in this document rests on. §3.6 places (BCG-AL) on the ladder of shifted-prime results, where it is the θ = 1 endpoint against a current unconditional 0.679.
- **§§3.7–3.8 test all of it against computation.** §3.7 asks whether representations *exist* (a cheap sieve, verified to 10⁶). §3.8 asks the much stronger question of whether the *number* of them matches the singular series, residue by residue. *(A third test — which of the competing odd-n readings realises the three-part family — is in `three-part-family-split.md` (archived: its S4/S5/S7 split predates the entangled-generator correction — read it for the derivation, not the verdicts). It is kept out of the main line because its conclusions concern runners-up: S4 wins at no residue asymptotically, so the split it predicts does not enter any share of n.)*

Two throughlines are worth holding onto while reading. **The ceilings are ceilings of families, never bounds on μ\*(n)**: they say what a specific balanced shape guarantees, and individual n exceed them freely by the escape routes of §4.3. And **every constant in the section traces back to η**, hence to the factorisation of r − 1 — which is why a framework about permutation groups ends up depending on the distribution of shifted primes.

### 3.1 Two parts at even n (S3), and why 1/4 needs a safe prime

To reach the two-part cap the configuration needs c ≈ r ≈ n/2 with the foreign block at **full efficiency**: cap(r) = C(r,2) requires the twist to have order (r−1)/2 or r−1, and Lemma B′ forces it to be a power of the top prime q. So r − 1 = 2qᵉ or qᵉ. The clean case is **r a safe prime** — r = 2s + 1 with s prime, so q = s, e = 1 — which is why safe primes are the objects the notes keep returning to.

The representation required at even n is therefore: **n = c + r with c a prime power near n/2 and r a safe prime near n/2.** Taking the leading case c prime, this is the Bateman–Horn system

> f₁(x) = x,  f₂(x) = (x−1)/2,  f₃(x) = n − x

— r, its Sophie Germain partner, and the complementary prime — so the predicted count of representations is

> R₂(n) ~ 𝔖₃(n) · n / (2 log³ n),  with 𝔖₃(n) = ∏_{p>2} (1 − ω(p)/p)(1 − 1/p)^{−3}, ω(p) = 3 for p ∤ n(n−1) and correspondingly fewer otherwise.

The exponent is what matters: **three log factors, so ~n/log³n representations.** Existence is therefore not the binding constraint at even n where the system is locally soluble; the count grows. *Heuristic*, and unproven in every case — a ternary problem with two of the three conditions on the same variable, beyond current technology in the same way binary Goldbach is.

> **Even n carries an ℓ = 3 obstruction.** Substituting r = 2s+1, the system is {s, 2s+1, n−2s−1}, with roots mod 3 at s ≡ 0, 1 and 2(n−1). These are distinct — so ω(3) = 3 and the singular series vanishes — exactly when **n ≡ 2 (mod 3)**. Re-optimising at the reduced efficiency gives x² = (1−x)²/3, hence x = 1/(1+√3) and **cap = 1/(1+√3)² ≈ 0.13397**. So δ₀^even = 1/4 holds for n ≢ 2 (mod 3), and 0.13397 otherwise.
>
> *This is one instance of a general pattern, worked out in §3.3.* That section establishes that ℓ = 2 and ℓ = 3 are the **only** primes that can obstruct any of these systems — because each is three linear polynomials, so ω(ℓ) ≤ 3 and an obstruction needs ω(ℓ) ≥ ℓ — that no higher power of 2 or 3 obstructs either, and how the resulting conditions translate from the variable s into congruences on n. It also gives the efficiency available in each class, in terms of the factorisation r − 1 = 2^a·u, and assembles the whole ceiling table. The two conditions above are the even rows of it: n ≢ 2 (mod 3) is the ℓ = 3 condition, and even n has no ℓ = 2 condition to satisfy, which is why only two constants appear at even n against four at odd n — six in all.

### 3.2 Three parts at odd n (S4, S5 and S7 at F = 2): the family, and its ceilings

#### 3.2.1 The family, and why odd n needs three parts

Odd n cannot use a balanced two-part split: c + r odd forces one part even, and an even prime foreign part must be 2, which is useless. So the even part would have to be the p-characteristic one, i.e. c = 2^a, leaving only ~log₂n candidate splits — the route counted at O(n/log n) in §4.3.

The route that avoids it is **three parts with two equal p-characteristic blocks**: n = 2c + r with c an odd prime power and r an odd prime, all parts odd. At full efficiency, balancing x² against η(1−2x)² gives the cap **1/9 at x\* = 1/3**; the ceilings at reduced efficiency, and the rung structure that raises them, are §3.3.

#### 3.2.2 Three readings of the same n, and where the block swap lives

**Three shapes realise this family, because there are two places the block swap can live.** The two equal c-blocks may be left unfused (**S4**), or fused into one class of two — and fusion by an involution admits two distinct layer assignments, which score differently and are *different census shapes*:

> **Cyclic-layer fusion — S7 at F = 2.** F = F_mid = 2, so the swap sits in Γ₁/Γ₂ alongside the twist and the foreign translations. **The twist is nevertheless full: d = c − 1, and the intra term is 2·C(c,2).** The block swap is realised by an *entangled generator* — a single z of order F·d acting as a block rotation whose step-multipliers generate 𝔽_c^×, so that z^F is the full twist and the block-permutation image is a **quotient** of the cyclic layer rather than a subgroup of it. The top prime q is *unconstrained*, so the foreign block's efficiency η is free.
>
>
> **Top-layer fusion — S5.** F = F_top = 2, which **forces q = 2**. Then F_mid = 1, nothing competes with the twist in the cyclic layer, d = c − 1, and the intra term is **2·C(c,2) for every odd prime power c**. The price is paid on the other side: with q = 2 the foreign twist must be a 2-power, so **η = 1/u** where u is the odd part of r − 1.

*The top-layer reading is Theorem 2.1.* That theorem's group is exactly this construction with the foreign block deleted, and it gives m\* = 2·C(m,2) for **every** odd prime power m, verified at m = 9 and m = 25, both ≡ 1 (mod 8). So no congruence on c can be attached to top-layer fusion, and any argument that derives one has silently assumed the swap is in the cyclic layer.

> **The gotcha, and how it was itself one level too shallow.** It is natural to reason "fusing two blocks puts C₂ somewhere, and C₂ competes with the twist" and to conclude that fusion *as such* costs the 2-part of the twist. Whenever a congruence on c appears in an argument about fusion, check which layer is being assumed.
>
> **The deeper gotcha, and the one that actually bites.** Asking *which layer* is assumed is not enough, because the tempting argument — "C₂ must sit somewhere, and a cyclic group has a unique subgroup of each order" — is invalid at **either** layer: it treats the fusion image as a *subgroup* of the cyclic layer when it is a **quotient**. Entangled generators (§3.2.3) exhibit the difference. So the standing check is: *whenever an argument constrains a layer by what subgroups it contains, ask whether the object being placed there is a subgroup or a quotient.* This confusion has produced four separate defects in this programme — most recently in `TemplateGroup`'s chain model (`small-degree-verification.md` §10) — which is enough to make it a checklist item.

#### 3.2.3 The orbital halving, and what c mod 4 does and does not buy

> **Why c ≡ 3 (mod 4) halves fewer orbitals: it is a statement about quadratic residues.** The split in the formula orb(c, d) = cd or cd/2 is not a coincidence of the bookkeeping; it is Euler's criterion. A block's intra-orbitals are the classes **±δ·T** for T the twist group, because the pairs {x, y} are unordered — the orbital of a pair depends on the difference y − x only up to sign. Take T = the quadratic residues, of index 2, and ask when ±T is all of 𝔽_c^×:
>
> > **−1 is a quadratic residue mod c exactly when c ≡ 1 (mod 4).** So at **c ≡ 3 (mod 4)** it is a non-residue, T ∩ (−T) = ∅, and **±T = T ⊔ (−T) = 𝔽_c^×** — every nonzero difference lies in one class, and the index-2 subgroup already gives a **single orbital containing all C(c,2) pairs**. At c ≡ 1 (mod 4), −1 ∈ T, so ±T = T and the same subgroup gives *two* orbitals of C(c,2)/2 each.
>
> *(Verified directly: at c = 7, 11, 19, 23, 83 the set ±QR has c − 1 elements and the orbital is exactly C(c,2); at c = 5, 13, 17, 29, 73, 137 it has (c−1)/2 and the orbital is C(c,2)/2.)*
>
> **This is the Paley graph, read from the other side.** The Paley graph is defined only for c ≡ 1 (mod 4) — precisely so that the residue relation is symmetric and gives an undirected graph on half the pairs. At c ≡ 3 (mod 4) there is no Paley graph: the residue relation is a *tournament*, and symmetrising it returns the complete graph. What is a defect for constructing an interesting graph is exactly what we want here, since we need one large orbital and not two.
>
> **What this does *not* buy is a cheaper block swap — and the tempting inference that it does is the central gotcha of this section.** Full 2-homogeneity normally costs the whole multiplicative group C_{c−1}; at c ≡ 3 (mod 4) it costs only the odd index-2 subgroup, so the factor 2 in c − 1 is not needed inside the block. From there it is natural to conclude that the freed 2 is what the cyclic layer spends on F_mid = 2, hence that **the fused rung is reachable exactly when the block does not need the 2 for itself** — a congruence condition on c. That conclusion is false. A block swap realised as an **entangled generator** — which has consequences beyond the scoring: its cycle type differs from a block permutation's, so it is the object whose *sign* matters in the A_n setting (`chiral-graph-properties.md` §3 rule (F2)) — takes z of order F·d acting as a block rotation whose step-multipliers generate 𝔽_c^×; then z^F is the full twist, and the block-permutation image is a *quotient* of the cyclic layer, not a subgroup of it. So a cyclic-layer fusion costs nothing on the matching side at **any** c, and no congruence on c is required for the fused rung.
>
> **What c mod 4 does instead is steer.** At F = 2, 2c ≡ 2 or 6 (mod 8) according to c mod 4, so r = n − 2c is reachable at **two** residues mod 8. At F = 4 it steers nothing, since 4c ≡ 4 (mod 8) for every odd c. That asymmetry — and not any property of c itself — is what separates the residue classes: the two F = 2 options differ by 4 mod 8 and so agree mod 4, which means the choice can turn r ≡ 1 (mod 8) into r ≡ 5 (mod 8), buying η = 1/2, but can never produce an r ≡ 3 (mod 4) and so never buys η = 1 or η = 1/3 where those are otherwise unavailable. Hence only the classes that need η = 1/2 benefit from the choice at all (§3.3.4a, §3.3.5).
>
> (The characteristic-2 case is separate and degenerate: at p₀ = 2 one has −1 = 1, so ±T = T always and the halving never applies — this is the `char2` flag in the scoring code, not an instance of the above.)

**No congruence on c prices a cyclic-layer fusion.** The fused intra term is 2·C(c,2) at every odd prime power c, so the cyclic-layer rung is strictly better than the unfused C(c,2) **everywhere**, with no congruence and no tie case. The four c mod 8 classes are still worth tabulating, because they are where v₂(c − 1) governs what Lemma C's strip leaves behind:

| c mod 8 | c − 1 | cost of cyclic-layer fusion | where the old arithmetic still applies |
|---|---|---|---|
| 3, 7 | 2·odd | **none** | — |
| 5 | 4·odd | **none** | Lemma C, if a foreign prime divides c − 1 |
| 1 | 8 \| c−1 | **none** | Lemma C, ditto — and the largest 2-part, so the strip bites hardest here when it bites at all |

**The surviving home of v₂(c − 1) is Lemma C's conjugation strip**, which cuts the twist when it shares a prime with a foreign block; the parity of what remains is still governed by v₂(c − 1). So the old arithmetic is a special case inside that regime, not a general law about fusion — and the orbital-halving argument above is what makes it work there.

#### 3.2.4 Three worked instances

**One n of each, with the terms.** The clearest way to see that these are three genuinely different shapes is to score all three readings at the same n and watch a different one win each time. Every row is n = 2c + r, and the bold entry is the value `mu_bound` records:

| n | c, r | S4 (unfused) | S7 at F = 2 (cyclic) | S5 (top) | the winning value, in full |
|---|---|---|---|---|---|
| **273** | c = 83 ≡ 3 (8)<br>r = 107, r−1 = 2·53 | 3403 — binds on **intra** C(83,2) | **5671** — binds on the **foreign** block, orb(107, 53) | 107 — binds on the **foreign** block at q = 2, orb(107, 2) | **5671 = min( 2·orb(83,41), orb(107,53) ) = min(6806, 5671)**, the other two terms being 6889 and 17762. Cyclic fusion doubles the intra term to 6806 and the foreign block then binds 17% below it — near, but not at, the balance point (x = 0.3040 against x\* = 0.29289) |
| **253** | c = 73 ≡ 1 (8)<br>r = 107, r−1 = 2·53 | 2628 — binds on **intra**, C(73,2) | **5256** — binds on **intra**, 2·C(73,2) at the **full** twist 72 | 107 — binds on the **foreign** block at q = 2, orb(107, 2) | **5256 = min( 2·C(73,2), 73², orb(107,53) ) = min(5256, 5329, 5671)**, the inter term being 15622. The cleanest exhibit of the fused rung's unconditionality: c ≡ 1 (mod 8), the 2-part of c − 1 as large as it gets, and the fused class still at its **full** twist |
| **531** | c = 137 ≡ 1 (8)<br>r = 257, r−1 = 2⁸ | 9316 — binds on **intra** C(137,2) | **257** — r − 1 has no odd prime factor, so at any odd q the foreign twist is trivial and orb(257, 1) = 257 binds; the rung exists and is worthless | **18632** — binds on **intra**, 2·C(137,2) | **18632 = min( 2·C(137,2), 137² ) = min(18632, 18769)**, the foreign and cross terms being 32896 and 70418. The two live terms differ by **0.7%**, but that near-tie is *structural* rather than a balance effect: a fused class always has intra = c(c−1) against within-class cross = c², so they sit a factor c/(c−1) apart at every c |

**Reading the losing entries.** The three readings share the same n, c and r and differ only in how the two c-blocks are treated, so the columns are directly comparable and the shortfalls are informative. At n = 273 the unfused reading loses by a factor 1.67 because it forgoes the doubling; the top-layer reading loses by a factor 53 because forcing q = 2 leaves the foreign block a twist of order 2 where q = 53 would give order 53. At n = 253 cyclic fusion is worth its full factor of 2 — 5256 against the unfused 2628 — *at c ≡ 1 (mod 8)*, where the 2-part of c − 1 is largest: the fused intra term clears the foreign term 5671 and the block's own 2-adic structure costs it nothing. At n = 531 the top-layer reading is worth exactly twice the unfused one, 18632 against 9316, since the twist is untouched and nothing else binds.

> **A case worth one line, because it looks like it should be interesting and is not.** At n = 247 (c = 73, r = 101, r − 1 = 4·25) the fused and unfused readings score **identically** at 2525: the foreign term orb(101, 25) binds below both intra terms, so fusion is free but buys nothing. The winner there is neither reading but a different shape, `4x41 + 1x83*` at 3280.

**A structural note visible in the last column.** For a fused class of F blocks the within-class cross term is **(F/2)·c² for even F and F·c² for odd F** — keyed on the parity of the **block count**, not on the top prime q. (The two conditions come apart under the corrected shape space, where F = F_mid·F_top need not be a q-power; keying the coefficient on q is correct only where every F is a q-power, so that even F forces q = 2.) At **F = 2**, which is every rung-B and rung-B′ configuration, the term is therefore **c²** at either top prime, against an intra term of at most c(c−1) — so the two sit within a factor c/(c−1) and the cross term never binds. The consequence is that a **fused class's minimum is essentially always its intra or its foreign term**, never its within-class cross — which is why the ceiling derivations of §3.3 balance only those two.

> *Verified by direct orbit computation rather than by reading the formula.* Building the group at c = 7 with two blocks, independent translations, a diagonal twist of order 3 (the odd part of c − 1 — one valid choice among several, not a forced one) and a block swap gives orbital sizes **{42, 49}** summing to C(14,2) = 91: intra 2·orb(7,3) = 42 and within-class cross **49 = c²**, not 2c². That is the F-keyed rule, and it agrees with the orbital count of `orbital-evasiveness-notes.md` §9.7, whose ⌊F/2⌋ term gives exactly one within-class cross orbital at F = 2.

The bold values are what `mu_table_safe_v5_code_v3.csv` records, under the witnesses `p=137 q=2: 2x137 + 1x257*`, `p=83 q=53: 2x83 + 1x107*` and `p=73 q=53: 2x73 + 1x107*`. Note what the n = 531 and n = 253 rows show together: **both** reach the full twist at c ≡ 1 (mod 8) — one through the top layer and one through the cyclic layer. The two layers agree, which is the content of §3.2.3 in one line.

#### 3.2.5 The split in the computed table

**The split is visible in the table, and it is by q rather than by c.** Over the `2×c + 1×r*` winners of the 2,186-row prefix [6, 2600], separated by top prime (the full-range recount is the box below):

| | winners | c mod 4 | u = odd part of r − 1 |
|---|---|---|---|
| **q odd** (cyclic-layer, S7 at F = 2) | 395 | **no congruence: c mod 8 = {1: 92, 3: 100, 5: 101, 7: 96}**, i.e. **193 at c ≡ 1 (mod 4)** against 196 at c ≡ 3, plus 6 at c even (p = 2) | unrestricted |
| **q = 2** (top-layer, S5) | 21 | 8 / 6 / 5 / 2 across 7 / 5 / 3 / 1 mod 8 — **no congruence** | only **1** (16 rows) and **3** (5 rows) |

**So the split is by q and by nothing else.** Neither row shows a congruence on c. **The cyclic-layer rung is available at every c**, so it carries the odd-n asymptotics alone and S4 wins nowhere. S5 is a third, supply-limited route that ignores c entirely and is rationed by u instead.

> **Recounted over [6, 10⁶]**, all 306,544 cyclic-layer winners at F = 2 (306,254 with odd c; the rest are 2-power blocks). The c mod 8 distribution is **{1: 76,787, 3: 77,591, 5: 75,976, 7: 75,900}** — flat to within 2.2%, and **49.9% of the odd-c rows sit at c ≡ 1 (mod 4)**. The prediction was that the congruence would disappear rather than merely weaken, and at four residues within two percent of each other over three hundred thousand winners it has: what remains is sampling noise, not a residual preference.

*How that translates into a proportion of n is a separate question — for a given n one takes the best c available near the balance point, not a random one — and it is worked out in `three-part-family-split.md` (archived: its S4/S5/S7 split predates the entangled-generator correction — read it for the derivation, not the verdicts).*

#### 3.2.6 Efficiency, and the count of representations

**Full efficiency is obstructed locally, and the obstructions split the ceiling by residue class.** Write **η** for a foreign block's efficiency, η = orb(r, t)/C(r,2) with t the q-part of r − 1 — the fraction of full 2-homogeneous capacity its twist reaches. (η rather than e, to keep clear of Euler's number.) Efficiency η = 1 requires the foreign twist to have order (r−1)/2, which Lemma B′ forces to be a power of q — so (r−1)/2 must be a prime power, the clean case being r a safe prime. Which n admit it, and at what efficiency, is settled in §3.3. Re-optimising δ(x) at reduced efficiency gives the other ceilings in closed form:

> at **η = 1/2**: δ(x) = min(x², 2x(1−2x), (1−2x)²/2) is maximised where x√2 = 1−2x, i.e. **x = 1/(2+√2) ≈ 0.29289**, giving **1/(2+√2)² = (2−√2)²/4 ≈ 0.08579**;
> at **η = 1/3**: **≈ 0.07180** at x ≈ 0.2679.

Where the family is locally soluble the predicted representation count is ~𝔖₃(n)·n/log³n, with

> 𝔖₃(n) = ∏_{p>2} (1 − ω(p)/p)(1 − 1/p)^{−3},  ω(p) = #{r mod p : r(r−1)(n−r) ≡ 0},

so ω(p) = 3 for p ∤ n(n−1) and smaller on the divisors, with the 2-adic and 3-adic factors as computed in §3.3. *Heuristic*, and unproven — a ternary system with two conditions on the same variable, out of reach for the same reasons as binary Goldbach.

### 3.3 Local solubility, and the ceiling by residue class (S3, S4, and the fused rungs)

#### 3.3.1 The system, and which primes can obstruct it

Full efficiency needs (r−1)/2 to be a prime power, so with r prime and c = (n−r)/2 a prime power the requirement is a system of three conditions in one variable,

> f₁(r) = r,  f₂(r) = (r−1)/2,  f₃(r) = (n−r)/2,

of the same three-condition shape as the even case. Its singular series is positive iff ω(ℓ) < ℓ at every prime ℓ. For **odd ℓ** the forbidden residues are r ≡ 0, 1, n — a set of size at most three — so **only ℓ = 3 can be fatal**, and it is fatal exactly when **n ≡ 2 (mod 3)**. At **ℓ = 2** the division by 2 must be handled directly: full efficiency wants (r−1)/2 odd, so r ≡ 3 (mod 4), and then c = (n−r)/2 is odd only when **n ≡ 1 (mod 4)**; for n ≡ 3 (mod 4) the alternative r ≡ 1 (mod 4) gives 4 | r−1 and caps the efficiency at 1/2.

**Only ℓ = 2 and ℓ = 3 can obstruct, and no prime power beyond them.** Two facts, both needed.

*No prime beyond 3.* Each family's system is three *linear* polynomials in one variable with leading coefficients 1, 2, −2. For ℓ odd, none of these is divisible by ℓ, so every form stays genuinely linear mod ℓ and contributes at most one root: **ω(ℓ) ≤ 3**, and an obstruction requires ω(ℓ) ≥ ℓ, hence ℓ ≤ 3.

> **A uniform lower bound, which positivity alone does not give.** What the ladder needs is not that the singular series is positive at each n but that it is bounded below by an absolute constant — otherwise it could decay along a sequence of n and the predicted count fall below 1. It is, and the argument is short. A prime ℓ ≥ 5 cannot divide both n and n−1, so at most one root coincidence occurs, dropping ω(ℓ) from 3 to 2; and the factor with ω = 2 *exceeds* 1, so the bad primes only help. With ω(2) = 1 and ω(3) ≤ 2 contributing 4 and 9/8,
>
> **S(n) ≥ 4 · (9/8) · C₀ = 2.858249…,   C₀ = ∏ over ℓ ≥ 5 of (1 − 3/ℓ)(1 − 1/ℓ)⁻³ = 0.635166…,**
>
> uniformly in n. The corresponding count is then ≫ n/log³n — a one-sided bound with an absolute constant, which is what the argument uses. It is not two-sided: the upper side carries a log log n from the primes dividing n(n−1).

> **The caveat matters once the family is widened.** "Linear implies at most one root" holds only when ℓ does not divide the leading coefficient. If it does, the form degenerates to a constant, and a constant that happens to be 0 vanishes at *every* residue, giving ω(ℓ) = ℓ. That cannot happen here because the leading coefficients are 1, 2, −2. It does happen in the generalised family of `mu-theta-n2-note.md`, where the foreign block is written r = dq + 1 with d ∈ {2, 4, 6, 12}: at d = 6 and n ≡ 1 (mod 3) the third form is identically 0 mod 3. So the bound above is a fact about *this* system, not a general principle, and any widening of the leading coefficients reopens the question. Brute-force confirmation over all residues and all ℓ < 500 finds none, as the argument requires.

*No higher power of 2 or 3 either.* The singular series is a product of local densities σ_ℓ = (1 − ω(ℓ)/ℓ)(1 − 1/ℓ)^{−3}, one factor per **prime**, and ω(ℓ) counts roots mod ℓ only. Nothing is imposed mod ℓ²: the local condition being enforced is "f_i(s) is not divisible by ℓ", and divisibility by ℓ is decided mod ℓ. A residue s mod ℓ that avoids all three roots already guarantees ℓ ∤ f_i(s) whatever s is mod ℓ². So there is no obstruction at 8, at 9, or at any higher power.

#### 3.3.2 From the local conditions to the efficiency of a foreign block

*Then why do the conditions read mod 4 and mod 3 in terms of n?* Purely the change of variable. The system lives in s, with r = 2s+1 and (for odd n) c = m − s where m = (n−1)/2. The ℓ = 2 condition is a condition on **m mod 2**, and since m = (n−1)/2 that is a condition on **n mod 4**. The ℓ = 3 condition is on m mod 3, and 2 is invertible mod 3, so it is a condition on **n mod 3**. Hence mod 12 in n, with nothing finer available *from the local analysis*. Verified empirically: representability rates computed modulo 24, 36, 48, 72 and 144 show no spread within a fixed class mod 12 beyond sampling noise. (The ceilings below are keyed mod 12 as well, though for a partly different reason — which *rung* is reachable, §3.3.4 — so the agreement of the two moduli is a fact to check rather than assume.) The efficiency available in each class then follows from the structure of r − 1: writing r − 1 = 2^a·u with u odd and L the largest prime power dividing u, the best top prime gives

> **η = max(1/u, L/(2^{a−1}u))**, so **η = 1 exactly when either u = 1, or a = 1 and u is a prime power** — equivalently r − 1 ∈ {q^e, 2q^e}, the two cases being the **Fermat** primes (q = 2) and the **safe-prime-like** ones r − 1 = 2q^e with q odd.

The ℓ = 2 obstruction forces a ≥ 2, and hence η ≤ 1/2 **provided u > 1**; the ℓ = 3 obstruction forces 3 | u and hence η ≤ 1/3 generically, unless u is itself a power of 3; both together give η ≤ 1/6 subject to the same two provisos.

> **η = 1 has two sources, and the second is easy to miss.** The formula reads η = 1 as "u = 1, or a = 1 with u a prime power". The second disjunct is the familiar one — r a safe prime or r = 2q^e + 1 — and it is tempting to treat it as the only one and conclude that 4 | r − 1 caps η at 1/2. It does not: at u = 1 the efficiency is full for **every** a, because the whole of r − 1 is then a 2-power and q = 2 reaches all of it. These are the **Fermat** primes. In the computed table the branch produces **1,899 S5 winners at Fermat primes** — 1,883 on r = 65537 and 16 of shape `2×c + 257*`, the latter with densities from 0.10319 up to **0.16138** (n = 639, `2x191 + 1x257*`) against the generic cap 1/8 of the classes they sit in — at n = 475, 531, 555, 559, 583, 595, 639, 651, 679, 703, 711, 715, 735, 759, 795 and 799. (Four n that look like members are not: 451 and 819 are won by F = 4 shapes, `4x71 + 1x167*` and `4x139 + 1x263*`; 459 by `4x73 + 1x167*`; and 783 by `2x197 + 1x389*`.) `ladder_verify.py`'s `EFF` array computes η from r − 1 directly and so covers this case automatically; it is only in prose that the branch tends to get dropped.

#### 3.3.3 The ladder of rungs

**The shapes form a ladder, and each rung has its own balance point.** For odd n = (c-part) + r\*, with x = c/n:

| rung | shape | census | intra density | cap | balance point |
|---|---|---|---|---|---|
| **A** | one c-block + foreign | **S3** at odd n, needing c = 2^a | x² | η/(1+√η)² | √η/(1+√η) |
| **B** | two c-blocks fused in the **cyclic layer** + foreign | **S7 at F = 2** (no congruence on c) | 2x² | 2η/(√2+2√η)² | √η/(√2+2√η) |
| **B′** | two c-blocks fused in the **top layer** + foreign | **S5**, forcing q = 2 and hence η = 1/u | 2x² | same as B | same as B |
| **C** | two c-classes **unfused** + foreign | **S4** | x² | η/(1+2√η)² | √η/(1+2√η) |

with **A > B = B′ > C** in every class. The cross term binds at none of the four, so each rung's optimisation is valid on its own terms and the only question is which rung is *reachable* at a given n. Behind the ladder is a change of variable. Since (√F + F√η)² = F(1 + √(Fη))², the fused cap simplifies to

> **cap_F(η) = η/(1 + √(Fη))²**,

which is the k-class formula η/(1 + k√η)² at **k = √F**. So *fusing F blocks is worth exactly √F unfused classes*: F = 2 sits at k = √2, strictly between the one-class rung A (k = 1) and the two-class rung C (k = 2), and **F = 4 sits at k = 2, coinciding with rung C identically** — the two shapes differ in every structural respect and agree in cap at every η, so a matching value never identifies the shape. Equivalently **cap_F(η) = cap₁(Fη)/F**, which is why one rung's value at η is exactly half the next's at 2η: (5 − 2√6)/2 at (F = 4, η = 1/6) against 5 − 2√6 at (F = 2, η = 1/3).

> **A rung is not an escape.** Rung A needs c even, hence c = 2^a — only ~log₂n choices, so its optimum is usually out of reach. It is sometimes described as the "2^a + r\* escape", which misreads it: it is the *top* rung of this ladder, not a way around the ladder, and its rarity is a supply fact rather than a structural one.

#### 3.3.4 Which rung is reachable, and why the answer is mod 12

**Reachability imposes nothing beyond mod 12.** A cyclic-layer fusion keeps the full twist at any c (§3.2.3), so **the matching side imposes no congruence at all** and the keying follows from the foreign side alone:

> **At F = 2 the 2-adic condition drops from mod 8 to mod 4.** With c mod 4 free, 2c ≡ 2 or 6 (mod 8), so r = n − 2c reaches two residues mod 8 — and they differ by 4, hence agree mod 4. So what n determines is **r ≡ n − 2 (mod 4)**, and nothing finer. Then η = 1 needs r ≡ 3 (mod 4), i.e. **n ≡ 1 (mod 4)**; η = 1/2 needs r ≡ 5 (mod 8), which sits inside r ≡ 1 (mod 4), i.e. **n ≡ 3 (mod 4)** — and the freedom in c mod 4 is exactly what guarantees the mod-8 residue 5 is reachable rather than 1. A condition mod 4 for the 2-adic part, mod 3 for the ℓ = 3 obstruction: **mod 12.**
>
> **At F = 4 a genuine mod-8 condition survives, and is degenerate where it is used.** Here 4c ≡ 4 (mod 8) for every odd c, so r ≡ n − 4 (mod 8) is pinned and c has no say. F = 4 attains the ceiling only at n ≡ 11 (mod 12), whose two mod-24 residues 11 and 23 give n ≡ 3 and 7 (mod 8), hence r ≡ 7 and 3 (mod 8) — **v₂(r − 1) = 1 either way.** So the mod-8 condition is real in the derivation but constant on the class, and it produces no mod-24 structure in the table.

So the ceilings are keyed **mod 12**, and the same modulus decides local solubility (§3.5.4) — two distinct questions that happen to answer alike (§3.5.4 says why that is a coincidence worth not leaning on). **Gotcha: a grouping that puts 7, 15 in one row and 3, 19 in another is the way to reintroduce a spurious mod 24**, since 15 ≡ 3 and 7 ≡ 19 (mod 12), so such a grouping cuts across mod-12 classes. All four share a row. *Confirmed empirically: over n ∈ [24000, 48000] the per-residue sup agrees in cap, F and η across every pair {a, a+12} (`ceiling_rederive.py`). The old "100% or 0% over 15,000 values per residue, no boundary cases" measurement was made against a condition that does not hold, and is void.*

> **Rung B′ obeys no congruence at all, and is rationed on the other side instead.** Top-layer fusion reaches 2·C(c,2) for every odd prime power c, so B′ is available at every odd n and the mod-24 argument says nothing about it. What limits it is that F_top = 2 forces q = 2, the foreign twist is then the 2-part of r − 1, and **η = 1/u** with u the odd part. Reading cap_2(1/u) = (1/u)/(1 + √(2/u))² down the odd u:
>
> | u | 1 | 3 | 5 | 7 | 9 | 11 |
> |---|---|---|---|---|---|---|
> | cap₂(1/u) | 0.17157 | 0.10102 | 0.07505 | 0.06068 | 0.05133 | **0.04468** |
>
> So B′ clears (5 − 2√6)/2 = 0.050510 — the **old class-23 figure**, which is cap₄(1/6), equivalently the unfused rung C at η = 1/6, and *not* cap₂(1/6) — exactly when **u ≤ 9**, i.e. when r = 2^a·u + 1 for one of five small odd u. Measured instead against the worst class ceiling the F = 2 rungs actually reach, cap₂(1/6) = (2 − √3)/4 = 0.066987, the condition tightens to **u ≤ 5**; either way the family is exponential and the conclusion below is unchanged. That is an exponential family: it supplies O(log n) candidate r per n, hence reaches O(n/log n) values of n by the counting of §4.3 — the same tier as the other escapes, and **it therefore leaves every ceiling in the table below untouched.** The observed u are 1 and 3 and nothing else: 1,883 winners at r = 65537 and 16 at r = 257 (u = 1); 108 at r = 12289 = 3·2¹² + 1 and 5 at r = 769 = 3·2⁸ + 1 (u = 3). The Fermat branch above is this rung at u = 1, which is why reading that branch as an O(1) phenomenon tied to the five known Fermat primes understates it — the family is r = 2^a·u + 1 with u a small odd prime power.

#### 3.3.4a The efficiency available at each (class, F), by congruence

The ceiling of §3.3.5 is a joint optimum over the fusion count F and the efficiency η. §3.3.4 settles which *rung* a class reaches at F = 2; this settles the η available at each F, which is what the joint optimum ranges over. Two independent conditions multiply, and both are congruences on n.

**The 2-adic condition.** Nothing constrains c mod 4 (§3.2.3), so F·c mod 8 is determined by F alone — and the two F values that matter behave differently:

> - **F = 4** — 4c ≡ 4 (mod 8) for *every* odd c, so F·c is determined mod 8 with **no premise about c at all**. The F = 4 rows below are therefore exactly as they were, which is why the classes whose optimum takes F = 4 need no premise about c.
> - **F = 2** — 2c ≡ 2 or 6 (mod 8) according to c mod 4, both now available. So r = n − 2c is reachable at **two** residues mod 8, so the F = 2 rows have a choice. Since the two differ by 4 and hence agree mod 4, that choice is confined to converting r ≡ 1 (mod 8) into r ≡ 5 (mod 8) — i.e. to buying η = 1/2, never η = 1 or η = 1/3.

In either case r = n − F·c is determined mod 8, and the best case r − 1 = 2^v·q^e gives

> **η₂ = 2^(1−v)**,  where v = v₂(r − 1) is read off r mod 8: **v = 1** at r ≡ 3, 7; **v = 2** at r ≡ 5; **v ≥ 3** at r ≡ 1.

**The 3-adic condition.** If 3 | r − 1 is forced then the odd part of r − 1 carries a factor 3, and for that odd part to be a single prime power it would have to be a power of 3 — the family r = 2^v·3^e + 1, which is density zero. Generically the odd part is 3·(prime power), so **η is cut by 3**. Whether 3 | r − 1 is forced depends on F mod 3:

> - **F ≢ 0 (mod 3).** c mod 3 is free, so r can be steered to 2 (mod 3) by solving F·c ≡ n − 2 — *unless* that forces c ≡ 0 (mod 3), which happens exactly at **n ≡ 2 (mod 3)**. This is the ℓ = 3 obstruction of §3.3.1 seen at the level of the fused family.
> - **F ≡ 0 (mod 3).** Now r ≡ n (mod 3) is forced. The cut applies at n ≡ 1 (mod 3); and at n ≡ 0 (mod 3) one gets 3 | r, so **the shape does not exist** at all for prime r > 3.

Multiplying, **η = η₂ / (3 if cut else 1)**, which is the η column of §3.3.5.

> **Where mod 8 is not enough, and why it no longer forces a deeper keying.** At r ≡ 1 (mod 8) the rule above gives only v ≥ 3. The exact value needs mod 16: with c mod 4 free, 4c ≡ 4 or 12 (mod 16), so r ≡ n − 4 or n − 12 (mod 16), and **n mod 16 is not determined by n mod 24** either way. The class splits, with the better of the two options available at each n: v = 3 and η₂ = 1/4, or v = 4 and η₂ = 1/8. That affects the F = 4 entry at three classes, 5, 13 and 21. **None of them is a class whose optimum takes F = 4**, so the loosening is harmless here and the guarantee at those cells is unchanged or better. Of the classes that do take F = 4, **11 and 23 have r ≡ 3 or 7 (mod 8), hence v = 1 exactly** — the smallest value available, pinned, and undisturbable by any deeper modulus, which is why no deeper modulus can disturb them. Classes 7 and 15 sit outside the F = 4 group entirely, to an F = 2 reading at η = 1/2 (§3.3.5), so no class whose optimum takes F = 4 is exposed to the mod-16 refinement. **The binding cells are precisely those where the 2-adic valuation is pinned at the bottom, and there it is pinned at v = 1 for both mod-24 residues of the class** — which is why no modulus deeper than 12 appears in the table, though mod 8 appears in the derivation (§3.3.4).

*What this fixes and what it does not.* The η values are consequences of the congruences, so they can be checked by hand and do not rest on a search. What is not settled here is **supply**: that primes of the required form r = 2^v·q^e + 1 exist near the balance point in the density §3.4's windowing needs is a Bateman–Horn statement, exactly as elsewhere in this section. The congruence analysis answers whether such an r is *obstructed*, not whether it *occurs*.

#### 3.3.5 The ceiling table

> **These are ceilings of the family, hence floors for μ\* — they do not bound δ(n).** The number in each row is the most the balanced shape can extract in that class, so it is exactly the δ₀ of the ladder: μ\*(n) ≥ δ₀·C(n,2) whenever n admits the representation. Other shapes routinely do better and are not constrained by it. A single fused class reaches 1/F and so exceeds every row here; at odd n the shape 2^a + r\* sidesteps the three-class balance entirely — n = 1015 = 512 + 503\* gives δ = 0.24534 against 1/8 for its class. Over the computed table **7,950 of the 52,038 one-foreign winners in class 11 (mod 12) exceed that class's ceiling 7 − 4√3** (§3.3.8's box). Read the rows as "what this family guarantees", never as "what n can achieve".

| n mod 12 | which rung attains the cap | shape | η | **x\* = c/n** | x\* | cap, closed form | cap |
|---|---|---|---|---|---|---|---|
| 0, 4, 6, 10 | k = 1, no fusion question | S3 | 1 | **1/2** | 0.50000 | **1/4** | 0.25000 |
| 2, 8 | k = 1 **tied with F = 3** | S3, **and S7 at F = 3** | 1/3 (S3); 1 (F = 3) | **(√3 − 1)/2** | 0.36603 | **(2 − √3)/2** | 0.13397 |
| 1, 9 | **B alone** | S7 at F = 2 | 1 | **(2 − √2)/2** | 0.29289 | **3 − 2√2** | 0.17157 |
| **3, 7** | **B alone** | S7 at F = 2 | 1/2 | **1/4** | 0.25000 | **1/8** | 0.12500 |
| 5 | **B alone** | S7 at F = 2 | 1/3 | **(√6 − 2)/2** | 0.22474 | **5 − 2√6** | 0.10102 |
| **11** | **F = 4** | S7 at F = 4 | 1/3 | **(2 − √3)/2** | 0.13397 | **7 − 4√3** | 0.07180 |

> **The two obstructed even classes have a second attainer, and it is not an escape.** At n ≡ 2, 8 (mod 12) the ℓ = 3 obstruction cuts S3 to η = 1/3, giving cap₁(1/3) = (2 − √3)/2. The shape n = 3c + r with c an odd prime and r a **safe** prime is unobstructed there — mod 3 it forces the safe-prime residue rather than a vanishing singular series — and cap₃(1) = 1/(1 + √3)² is the *same constant*, by cap_F(η) = cap₁(Fη)/F at F = 3, η = 1. So the cap is attained by two structurally different shapes at these two classes, and the tie is exact rather than approximate. **This is the only place an odd fusion count sets a ceiling**, and it is confined to even n: at odd n odd F forces c = 2^a and is an escape (§4.3), while at the unobstructed even classes S3's 1/4 beats 0.13397 outright. Odd F ≥ 5 is excluded everywhere by cap₅(1) = 0.09549 < 0.13397. *Measured:* over n ∈ [15000, 30000] a congruence-free scan of the generic family returns sups of 0.13397 (F = 1, η = 1/3) and 0.13395 (F = 3, η = 1) at both classes, and over [6, 10⁶] 66,905 of the 68,927 F = 3 winners are even n, every one at n ≡ 2, 8 (mod 12) and all but 64 at a safe prime, taking 40% of those two classes; the other 2,022 are odd n at c = 2^a, the escape. *Gotcha: "odd F is always an escape" is true only at odd n, and the sentence's own arithmetic — F·c even forcing c = 2^a — is what silently selects that half.*

> **How fast the ceiling is approached.** These caps are suprema, attained only in the limit: at each n the loss is set by how close an admissible configuration sits to the balance point, and for class 11 that loss is **Θ(log³n/n)** with the leading constant given by the same singular series as §3.4. Worked out and tested against both the ladder to 10⁶ and exact B(n) to 10⁴ in **`approach-rate-note.md`**, which is kept separate because its distributional half is a Cramér-model heuristic rather than a hypothesis of the kind this document carries. Nothing here depends on it.

> **The rung column answers "which (F, η) pair attains the cap here."** The cap is a *joint* optimum over the fusion count and the efficiency, not an optimisation of η at a rung fixed in advance: cap_F(η) = η/(1 + √(Fη))² is decreasing in F at fixed η, so fusing is never worth doing for its own sake, and is worth doing only when a larger F moves r into a residue class carrying a better η. §3.3.4a gives the η available at each (class, F) and `fusion-count-ceilings.md` works the trade-off; the entries here are their output.

> **At odd n the fusion count must be even, and the search over F is finite.** With c odd and r an odd prime, n = F·c + r forces F even: odd F makes Fc odd and r = n − Fc even. The F-search then closes on an argument needing no arithmetic at all — since η ≤ 1, **cap_F(1) = 1/(1 + √F)²** bounds the entire F-slice, and that is below 7 − 4√3 for every F ≥ 8. So only F ∈ {2, 4, 6} can attain any of these caps, and §3.3.4a gives their efficiencies. **Gotcha: cap₄(1) = 1/9 is the absolute ceiling of the F = 4 slice, and it is not the ceiling of any class** — every class that could otherwise take F = 4 at full efficiency reaches 1/8 through F = 2 at η = 1/2 instead, since 2c ≡ 2 or 6 (mod 8) puts r ≡ 5 (mod 8) within reach. A row quoting 1/9 as a class cap has read an F-slice bound as a class bound.

> **Where F = 4 beats F = 2, and why it is a mod-8 effect.** At F = 4, 4c ≡ 4 (mod 8) for every odd c, so r ≡ n − 4 (mod 8) is pinned with no condition on c at all, giving v₂(r − 1) = 1 and no 2-adic cut on the foreign efficiency. At F = 2, by contrast, 2c ≡ 2 or 6 (mod 8) according to c mod 4, so r reaches **two** residues mod 8 — and they differ by 4, hence agree mod 4, which bounds what the choice can buy.
>
> **At n ≡ 11 (mod 12), F = 4 wins**: the two F = 2 options both land on r ≡ 1 (mod 4), so with the ℓ = 3 obstruction the best F = 2 can reach is η = 1/6 and **cap₂(1/6) = (2 − √3)/4 = 0.066987 < 7 − 4√3 = 0.071797**. The margin is 0.0048, which is what §6.6's disjunction-collapse consumes. *Gotcha: 0.050510 = (5 − 2√6)/2 is **not** cap₂(1/6) — it is cap₄(1/6), equal to the unfused rung C at the same η, and it is the old class-23 figure. Quoting it here overstates the F = 4 margin by a factor of four; the next rung down from 7 − 4√3 is (2 − √3)/4, as §6.6 records.* The D = 24 obstruction is a property of F = 2 in that class.
>
> **At n ≡ 3, 7 (mod 12) it loses.** There the choice in c mod 4 puts r ≡ 5 (mod 8) within reach, so F = 2 attains η = 1/2 and cap₂(1/2) = 1/8, above the F = 4 value 1/9. Both mod-24 halves of each class reach it — which is what makes these two classes a single row of the table.
>
> **A gotcha in this box's shape.** The tempting inference is that a fused rung must pay for its fusion count out of the 2-part of c − 1, making the whole comparison a statement about c. It is not: the matching term is F·x² unconditionally (§3.2.3), and every congruence above is on **r**. Any argument here that constrains c is either steering r or wrong.
>
> *Confirmed independently of the congruence argument.* `ceiling_rederive.py --mod12` scans real configurations of the generic family — c a prime ≥ 5, twist a prime power at q ≥ 5, F even — and takes the empirical sup of density per residue class, with the four escapes of §3.3.8 excluded; `--no-filter` puts them back, and is the control showing the filter is what separates the two. Over n ∈ [45000, 90000] the sup at classes 7 and 15 is 0.124987 and 0.124985 against 1/8, attained at F = 2, η = 1/2 and c/n = 0.24999, 0.25001 against the predicted x\* = 1/4 — and **both witnesses sit at c ≡ 1 (mod 4)** — the branch a c-congruence would have excluded. At 11 and 23 the same scan returns 0.071791 and 0.071793 against 7 − 4√3 = 0.071797, attained at F = 4, η = 1/3, x\* = 0.13398 against 0.13397: **unchanged, as the F = 4 argument requires.** All eight other odd classes reproduce their tabulated constants to four places from below. *(Run without the escape filter and the sup exceeds the cap — on the shipped `--no-filter` log over n ∈ [8000, 16000], at classes 3, 5, 7 and 11 (mod 12), by 1.74× at class 11 — every time via c or oddpart(r−1) a power of 2 or of 3. Which classes fire is range-dependent, so requote against the log rather than carrying a class list forward; that they are §3.3.8's documented O(n/log n) routes is not, and their appearance is a check on the filter rather than on the table.)*

> **Where ties come from, and where they do not.** A tie means two shapes return the same *value*. **No congruence on c produces one:** the fused reading returns 2·C(c,2) at every c and so strictly beats the unfused C(c,2), at every residue. Ties arise only when the binding term is one that fusion does not touch — as at n = 247, where a foreign term binds below both intra terms — and that is a property of the configuration, not of c. The identity cap_B(1/4) = cap_C(1/2) is a genuine coincidence of the cap formula at η = 1/2, true as arithmetic, but it does not describe two *reachable* shapes and should not be read as a tie condition.

> **What a row hides, and why it is still one row.** The rows group residues sharing a cap, an η and a shape, and they group residues whose *foreign* residue differs — at (F = 2, η = 1) the mod-24 residues 1, 9, 13, 21 split into r ≡ 3 and r ≡ 7 (mod 8) yet share the n ≡ 1, 9 (mod 12) row. Every row is like this: a mod-12 class contains two mod-24 halves with different foreign arithmetic and the same cap. Two things the halves do **not** share, needed downstream:
>
> - **The Bateman–Horn system differs between a class's two mod-24 halves.** At n ≡ 11 (mod 12) the optimum needs r ≡ 7 (mod 24) on the half n ≡ 11 and r ≡ 19 (mod 24) on the half n ≡ 23 — the *ceiling* is the same, by the mod-12 law, but the singular series and hence the supply constants are computed per residue, not per row. §3.5's counting keeps them separate.
> - **The second-best shape is a tie of two rungs, and it is the same tie in both halves.** Both fall to (2 − √3)/4 = 0.066987 if the F = 4 optimum is unavailable, reached at **F = 2** with η = 1/6 and equally at **F = 6** with η = 1/2 — cap₂(1/6) = cap₆(1/2) = (2 − √3)/4 identically, by cap_F(η) = cap₁(Fη)/F. *An earlier form of this bullet gave F = 2 to the half n ≡ 11 (mod 24) and F = 6 to the half n ≡ 23, on the grounds that the latter's F = 2 rung is worthless at η = 1/12. That is a mod-24-era reading: with c mod 4 free (§3.2.3), r ≡ 5 (mod 8) is reachable at F = 2 in **both** halves, so both get η = 1/6 there. The row's own gotcha applies to it — a separation of a from a + 12 must come from a mod-8 condition, and every mod-8 condition here is constant on the class.* An argument needing the runner-up therefore needs the tie, not a split; §7's disjunction-collapse is one such, and the 0.0048 margin is unchanged. *Confirmed by scan rather than by the congruences that produced the correction:* `ceiling_rederive.py --runners` takes the sup per fusion count and per mod-24 half over n ∈ [30000, 60000], and returns **0.066981 (F = 2, η = 1/6) and 0.066978 (F = 6, η = 1/2) at n ≡ 11, against 0.066973 and 0.066972 at n ≡ 23** — both routes live in both halves, all four within 2·10⁻⁵ of (2 − √3)/4, with F = 4 at 0.071791 and 0.071788 above them and F = 8 far below at 0.0481. The per-F sup is what the ceiling scan cannot supply, since that maximises over F and hides a runner-up at another one.
>
> Empirically the two behave alike, as equal caps predict: over n ∈ [2·10⁴, 1.2·10⁵] their ladder medians are 0.07047 and 0.07035, their fractions below cap 64.6% and 65.6%, and the regenerated worklist splits 1823 : 1824. The older observation that low-δ values concentrate at n ≡ 23 was largely a **selection effect** — that worklist was thresholded at 0.050510, which was class 23's own ceiling under the *unfused* reading, so 23 appeared on merely falling short of that cap while 11 had to fall 25% below a higher one.

> **A coincidence to keep in view when reading these numbers.** cap₄(η) = η/(1 + 2√η)² is *identically* the two-unfused-block formula cap_C(η) — immediate from cap_F(η) = η/(1 + √(Fη))², since √(4η) = 2√η. One orbit of four fused blocks and two unfused orbits are different configurations, in different census rows, with different part counts, and they agree at every η. So a matching value says nothing about which shape produced it: (5 − 2√6)/2 is both cap_C(1/6) and cap₄(1/6), and reading the old class-23 ceiling as an F = 4 rung on that basis would be an error.

Every entry is a unit in ℤ[√d] over a small denominator, as it must be, since only F and η enter. The pairings come from **cap_F(η) = cap₁(Fη)/F**, immediate from the closed form: one rung's value at η is exactly half the next rung's at 2η. Visible here as **3 − 2√2** at (F = 2, η = 1) against **(3 − 2√2)/2** at (F = 4, η = 1/2), and **5 − 2√6** at (F = 2, 1/3) against **(5 − 2√6)/2** at (F = 4, 1/6) — the latter being what n ≡ 11 (mod 12) falls to if the F = 4 optimum is unavailable.

#### 3.3.7 The global constant, and which residue attains it

Six distinct ceilings, keyed mod 12. **The global asymptotic constant is the smallest of them: 7 − 4√3 = 0.071797, attained at n ≡ 11 (mod 12)** — the two residues carrying the ℓ = 3 obstruction at odd n, which caps their efficiency at η = 1/3 even once F = 4 removes the 2-adic cut. That is the constant §5's floor is stated against.

> **Why the two mod-24 halves of the worst class tie, rather than one of them being worse.** Taking F = 4 removes any mod-8 dependence from the *outcome* — 4c ≡ 4 (mod 8) for every odd c, so r ≡ n − 4 (mod 8) is pinned and gives v₂(r − 1) = 1 at both 11 and 23 — leaving only the ℓ = 3 obstruction, which sees n mod 12 and cannot distinguish them. So the two halves of n ≡ 11 (mod 12) are equal — as, by §3.3.4, are the two halves of every class. **Gotcha, and a useful invariant:** a ceiling table that separates any a from a + 12 must be getting it from a mod-8 condition, and the only mod-8 condition in the derivation — F = 4's pinning of r ≡ n − 4 (mod 8) — is constant on the mod-12 class. So such a separation is a bug, not a refinement.

#### 3.3.8 Routes above the ceiling, and how the table is validated

> **Four routes lift individual n above the ceiling for their residue**, each by supplying a block whose size is a power of a fixed small prime, so that the divisibility which kills primality is harmless:
>
> - the ℓ = 3 residues when (r−1)/2 or c is a power of 3;
> - the ℓ = 2 residues when c is a power of 2, which turns the shape into the two-part 2^a + r\*;
> - the ℓ = 2 residues when r = 2^a·u + 1 with u a small odd prime power, so that rung B′ is available at a usable η — the u = 1 (Fermat) case being the commonest, with 1,883 instances in range at r = 65537 and 16 at r = 257;
> - the **odd** residues when a cyclic-layer-fused class of **odd** F — 3 or 5 blocks — is available, which at odd n forces c = 2^a and so is an escape. **Even F is not on this list**: at odd n, F·c is automatically even, c is unrestricted, and F = 4 is not an escape but the shape that *sets* the ceiling at 11 (mod 12) (§3.3.5). **Nor is odd F at even n**: there c is an ordinary odd prime, the supply is a full Hardy–Littlewood system, and F = 3 *attains* the ceiling at n ≡ 2, 8 (mod 12) rather than escaping above it (§3.3.5).
>
> **All four are O(n/log n) in n, and §4.3 proves it.** Each supplies O(1) usable block sizes per n, because the ceiling itself confines the block to a bounded ratio range; the remaining freedom is one prime, and that is where the log comes from. So they lift a vanishing proportion of n and leave the asymptotic constants untouched — but the proportion vanishes only logarithmically, so at any computed range they are visible rather than negligible.


> **What bounds an individual row is cap_F(η), not its class ceiling.** Over [6, 10⁶], **19,665 of the 796,763 one-foreign winners exceed their own class's tabulated δ₀**. In class 11 the *median* winner now sits at **1.00×** the tabulated cap and **7,950 of 52,038** exceed it, with a maximum of 2.81× — the class has settled onto its ceiling as the range grew (on the 2,600-frontier table the median was 1.14× and 34 of 60 exceeded; at 159,027 it was 0.99× — small-n excess that the singular series predicts should recede, and it has). So δ₀ is a guarantee for one specific balanced shape and not a description of typical behaviour; "generic ceiling" is the wrong reading of it. What *is* an upper bound, and holds without exception, is cap_F(η) evaluated at the configuration's own F and η: **0 of 796,763 rows exceed it**, and over the **423,102** fused-class-plus-foreign winners the maximum observed is **0.171573 at n = 999,685** (`2x292801 + 1x414083*`) — **cap₂(1) = 3 − 2√2 to six places**, so that ceiling is not merely an upper bound but an attained one. *(This is the row whose six-decimal density column rounded across the cap and produced the checker's one-in-a-million false positive, `pending-checks.md` A20b.)*

*How this is validated, and why the maximum alone would not do it.* A class maximum meeting its cap only shows the cap is **attainable**; it is met whenever some n in the class happens to have a good representation, and would go on being met even if a further condition were quietly suppressing most of the class. Two stronger checks are therefore needed, and both pass.

*Upper: no row exceeds its own cap.* Computing each winner's actual efficiency from its own foreign block and top prime, and comparing its density against cap(η) for that efficiency: over all **796,763** foreign-block winners of [6, 10⁶] — every one of them two-part, so every one is checked — **zero exceed it** (`validate_table_v3.py` group B, rerun 2026-10-19; closest approach 1.77·10⁻⁷ at n = 887,990). So δ(x) = min(x², 2x(1−kx), η(1−kx)²) bounds every individual row, not just the extremes.

*Lower: the distribution is uniform across classes.* An unmodelled obstruction acting on some residue would show as that residue failing to reach its cap, or as its bulk sitting systematically lower than its siblings'. The check must normalise by the class cap of §3.3 (keyed mod 12) and must **not** pre-filter by efficiency. Restricting to winners running at their class's generic efficiency is the natural-looking simplification and is exactly the filter that hides the escape rows, so a check written that way cannot detect an error in the class → η map at all — which is the one thing it is for. Over the whole table, normalised by cap(own η): every residue lands in 0.28–0.998, none exceeds 1. Normalised by the residue cap, the escapes push a minority above 1, quantified in §4.3. The per-residue δ/cap minima on the exact table run **0.471 (class 0, n = 72) to 0.693 (class 5, n = 6149)** — class 11 at 0.644 (n = 2759), class 4 at 0.497 (n = 1192); the older 0.327–0.653 at N = 20,000 were ladder figures, and the 0.327 at n = 688 was a ladder artefact — which is the spread expected from representation availability alone. Note that the odd-residue end of that range moved once the script was taught the two F = 2 fused rungs: the odd residues where a fused rung is reachable rose by 0.03–0.15 (worst odd residue 0.385 → 0.450) while **no even residue moved**, which is the control, since fusion does not arise at k = 1. Without the fused rungs those residues are measured against a ceiling the script structurally cannot reach.

**The ℓ = 3 obstruction has an escape, reaching O(n/log n) values (§4.3).** If (r−1)/2 or c is itself a power of 3, full efficiency returns, because the divisibility that kills primality is harmless for prime powers. Over [6, 10⁶] this lifts 2,250 rows of n ≡ 5 (mod 12) above that class's ceiling, to a maximum of 0.17150 (n = 67,193): 884 through a foreign r with (r − 1)/2 a power of 3 — 828 of them on the single prime r = 39367 = 2·3⁹ + 1, the rest on r = 1459, 487 and 163 — and 1,366 through a block c that is a power of 3. Candidates of the form r = 2·3^k + 1 are as thin as any other exponential family, so the escape supplies O(log n) candidates rather than n/log³n and should be read as a feature of the computed range. **The generic ceiling 0.0718 is the one to quote asymptotically.**

**Downstream.** The ceilings above are what §3.8 tests, each residue at its own x\*, and what `ladder_verify.py`'s `CAP` is keyed on.

### 3.4 The balanced window, and why it leaves the singular series intact

Every cap above is attained at a specific balance point — x = c/n equal to 1/2 at the unobstructed even classes, or the values in the table — so the representations that matter are not all representations of n but those in a window around that point. Whether the Bateman–Horn heuristic survives that restriction needs checking, because a window shrinking with n would turn each of these into a short-interval problem and put it out of reach.

It does not shrink. Each δ(x) is continuous with an **interior maximum**, so asking for δ ≥ δ₀ at any δ₀ strictly below the cap confines x to an interval of positive length, and that length is a fixed fraction of n rather than a vanishing one. Taking δ₀ = 0.9 × cap in each class:

| class (mod 12) | family, efficiency | F | cap | attained at x\* | x-window | width | F·width |
|---|---|---|---|---|---|---|---|
| 0, 4, 6, 10 | S3, k = 1, η = 1 | 1 | 0.25000 | 0.5000 | [0.474, 0.526] | 0.051 | 0.0513 |
| 2, 8 | S3, k = 1, η = 1/3 | 1 | 0.13397 | 0.3660 | [0.347, 0.399] | 0.051 | 0.0513 |
| 1, 9 | S7 at F = 2, η = 1 | 2 | 0.17157 | 0.2929 | [0.278, 0.304] | 0.026 | 0.0513 |
| **3, 7** | S7 at F = 2, η = 1/2 | 2 | 0.12500 | 0.2500 | [0.237, 0.263] | 0.026 | 0.0513 |
| 5 | S7 at F = 2, η = 1/3 | 2 | 0.10102 | 0.2247 | [0.213, 0.239] | 0.026 | 0.0513 |
| 11 | S7 at F = 4, η = 1/3 | 4 | 0.07180 | 0.1340 | [0.127, 0.140] | 0.013 | 0.0513 |

*Computed from δ(x) = min(F x², 2F x(1 − Fx), η(1 − Fx)²) with x = c/n; the x\* column reproduces §3.3.5's independently, which is the cross-check worth re-running whenever either table moves. This table is keyed mod 12, as §3.3.5 is. **The live hazard, and it is easy to hit: reading an odd row off the unfused rung gives a cap that is a real number attached to a real shape and simply not the class ceiling.***

> **The last column is an exact identity, not a near-coincidence.** For δ ≥ λ·cap the window is bounded by the two branches that meet at x\*: the increasing one gives F x² ≥ λ·F x\*², i.e. x ≥ x\*√λ, and the decreasing one gives η(1 − Fx)² ≥ λ·η(1 − Fx\*)², i.e. Fx ≤ 1 − √λ(1 − Fx\*). Writing u = F x\*, the width is
>
>   (1/F)·[1 − √λ(1 − u)] − (u/F)√λ = (1/F)·[1 − √λ(1 − u) − u√λ] = **(1 − √λ)/F**,
>
> in which η and x\* have both cancelled. So **F·width = 1 − √λ for every row**, here 1 − √0.9 = 0.051317. *Verified numerically at λ = 0.9, 0.99, 0.999 across all six (F, η) pairs, agreeing to seven places.* The rows differ in width only through F, and in the class's own footprint — the block occupies F·c of the n points — they are not merely comparable but **identical**.

So in every class the count required is of primes in an interval of length **c·n for an absolute constant c between 0.013 and 0.051** — not primes in a short interval. (The F = 4 row is the narrowest, at (1 − √0.9)/4 = 0.013, purely because the window is measured in x = c/n while the block occupies F·c of the n points; by the identity above, in the class's own footprint every row has the same width.) That is exactly the regime where the Hardy–Littlewood and Bateman–Horn heuristics are standard: the predicted count over the window is the full-range prediction times the window's measure, up to the smooth variation of 1/log across it, and no short-interval input is needed. The asymptotic ~𝔖(n)·n/log³n of §§3.1–3.2 therefore stands as written, with 𝔖(n) unchanged and only the constant scaled.

Two caveats, both real and both explaining why the observed maxima of §3.3 fall just short of their caps rather than meeting them.

**Approaching the cap costs — but linearly, not as a square root.** Requiring δ ≥ (1−ε)·cap confines x to a window of width (1 − √(1−ε))/F = **Θ(ε)**, by the identity above with λ = 1 − ε, so the predicted count degrades like ε·n/log³n. It stays positive for fixed ε but not uniformly in ε, so the caps remain suprema rather than values guaranteed to be attained at any particular n.

> **Gotcha: the exponent depends on the maximum being a kink, and √ε is the natural wrong answer.** A **smooth** interior maximum gives Θ(√ε) — δ ≈ cap − k(x − x\*)² yields |x − x\*| ≤ √(ε·cap/k) — and every δ(x) here does have an interior maximum, so the smooth estimate looks applicable. It is not: the maximum is where an *increasing* branch meets a *decreasing* one, so the window closes linearly. Check which kind of maximum is in play before quoting a rate.

**Exact balance is arithmetically impossible anyway, though the reason differs by row.** At the even two-part rows with x\* = 1/2 the balance point needs c = r, which admissibility forbids outright, since r is the foreign prime and c the p-characteristic block size and r ≠ p is required. At the odd rows c ≠ r at balance and the obstruction is instead integrality: x\* is irrational at 1, 9, 5 and 11 (mod 12), and at 3, 7 (mod 12), where x\* = 1/4 is rational, n is odd so c = n/4 is not an integer. Either way the caps are approached and never met, independently of any analytic question. *(The earlier form of this paragraph asserted that the three-part family needs c = r = n/3 at balance. No row has x\* = 1/3 — the three-part balance points are 0.2929, 0.25, 0.2247 and 0.1340 — so that was a legacy statement from an equal-three-part reading and has been replaced.)*

### 3.5 Which conjecture, exactly: parametric systems versus fixed ones

The systems of §§3.1–3.3 are routinely called "Bateman–Horn systems" in the working documents, and that is loose in a way worth correcting, because the imprecision hides where the difficulty actually sits.

#### 3.5.1 Two traditions, and which one these systems belong to

*The longer discussion that stood here — the fixed/parametric table, the comparison with ternary and binary Goldbach, and the uniformity trap — has moved to `parametric-hardy-littlewood.md` §4, which also states the one hypothesis, **(PHL)**, of which every (BCG) variant in the project is an instance. What follows is the summary this document needs.*

**Our systems are parametric, not fixed.** Writing r = dq + 1, the conditions become {q, dq + 1, (n − dq − 1)/F}. The third form has n in it, so each n presents its own system, and q ranges over a window of length ≍ n with no limit to take at fixed n. That is the Goldbach shape: the relevant conjecture is a Hardy–Littlewood representation conjecture for each n, not a Bateman–Horn asymptotic for one fixed system.

**What Bateman–Horn does supply** is the local formalism: the singular series, its positivity, and hence the classification of §3.3 (only ℓ = 2, 3 obstruct, acting through n mod 12). That part is on firm ground whichever tradition the systems belong to.

#### 3.5.2 How hard the parametric statement is

**One free variable carrying three primality conditions.** Ternary Goldbach (two free variables) is a theorem; binary Goldbach (one) is open; ours is one variable with three conditions, a Goldbach-type split together with a Sophie Germain pair. With side conditions dropped it implies binary Goldbach at even n and Lemoine at odd n. The disjunction over admissible d makes it weaker than a single system only at classes with more than one d.

**Only positivity is needed, and the almost-all form is within reach of the circle method.** Almost-all results exist for binary Goldbach (Estermann; Montgomery–Vaughan; Pintz), and `bcp-to-floor.md` carries the method over to our systems under (BH-SW). The all-large-n form is of Goldbach difficulty. Friedlander–Granville is the standard warning against assuming uniformity that is not there; `parametric-hardy-littlewood.md` §4.3 explains why it does not *refute* (BCG-AL), whose coefficients are fixed, but also why no fixed-system hypothesis yields it. **These two forms are (BCG-AL) and (BCG-AA) of §3.5.3.**

#### 3.5.3 The hypothesis (BCG), in two quantifier strengths

*Both variants are instances of the general **parametric Hardy–Littlewood hypothesis (PHL)** for one finite table of affine-linear systems, as are (BCG_{1/5}) and the μ\*_cyc cells; see `parametric-hardy-littlewood.md` §3.*

**The hypothesis, stated.** Everything conditional in this document rests on one statement, which is worth writing out rather than gesturing at, since its exact shape is what §§3.3–3.4 have been determining. It is stated in **two variants that differ only in their quantifier over n**, because they have sharply different status: one is believed but unreachable from any fixed prime-tuple system, the other is reachable and is what the analytic route actually delivers.

*(The name is **bounded-cofactor Goldbach**: "bounded cofactor" is clause 3's d ≤ 12, the same condition that defines the set S_D of §6.8, and "Goldbach" is the additive-decomposition difficulty of clause 1. The name deliberately avoids the letter H, which in the literature means Schinzel's hypothesis — `literature-findings.md` uses it in that sense, and the collision was the reason to rename.)*

> **Hypothesis (BCG-AL)** *(all large n)*. Write (F, η) for the fusion count and efficiency that attain n's class ceiling, as tabulated by residue mod 12 in §3.3.5 — so **F = 1** at even n, **F = 2** at n ≡ 1, 3, 5, 7, 9 (mod 12), and **F = 4** at n ≡ 11 (mod 12) — and put **d = 2/η**. Then every sufficiently large n admits a prime q, a prime r and a prime power c with
>
> 1. **the shape** — **n = F·c + r**, with F as above;
> 2. **the balance** — c/n lies in the window around n's own balance point x\* = √η/(√F(1 + √(Fη))), as tabulated by residue class mod 12 in §3.3.5; equivalently δ ≥ (1 − ε)·δ₀(n) for a fixed ε > 0;
> 3. **the efficiency** — r = d·q + 1 with **d ∈ {2, 4, 6, 12}**, the value being the one §3.3.4a makes available at n's (class, F): d = 2 at the unobstructed even classes and at n ≡ 1, 9 (mod 12); **d = 4 at n ≡ 3, 7 (mod 12)**; d = 6 at n ≡ 2, 8 (mod 12), at n ≡ 5, and at **n ≡ 11**; d = 12 at none of the ceiling-setting cells, since at class 11 the F = 4 reading at d = 6 beats the F = 2 rung that would need it;
> 4. **coherence** — r ∤ c − 1, so that the cyclic layer stays cyclic with the c-block at full twist.
>
> **There is deliberately no clause on c.** The intra term is F·x² at every c, since a fused matching class keeps its full twist (§3.2.3), so a congruence condition on c would both be unnecessary and cost a factor 2 in supply for every fused shape. If one appears in a derivation here, it is steering r (§3.3.4a) or it is wrong.
>
> Condition 3 delivers a foreign twist of order q, hence efficiency η = 2/d; conditions 1–2 place the configuration at its class ceiling; condition 4 is Lemma C. Given all four, Part E of `enumeration-proof.md` builds an Oliver group with m\* ≥ δ₀(n)·C(n,2), which is the ladder's top rung (Proposition 5.2′ of the notes) and the asymptotic half of §5's floor conjecture.
>
> **The F = 4 clause is not a refinement but a load-bearing one.** The two residues that attain the global constant 7 − 4√3, and hence set §5's asymptotic floor, are 11 and 23 — both F = 4. A version of (BCG) quantifying only over n = 2c + r at odd n does not deliver δ₀ at those two classes, so it does not imply the floor it is invoked for.

> **Hypothesis (BCG-AA)** *(almost all n)*. Clauses 1–4 exactly as above, but required only for all but **O(x/(log x)^A)** of the n ≤ x, for every fixed A > 0.

**How the statement is organised: a specification and a quantifier.** Both variants have the form *Q n: W_Σ(n)* — a quantifier Q applied to a **witness predicate** W_Σ at a single n — and the two ingredients are deliberately kept separate.

- **The specification Σ** is the data clauses 1–4 are built from: for each residue class of n mod 12, the fusion count F, the admissible cofactors d, and the window for the class share around the class's balance point x\*, together with the density target δ_Σ(n) that the window delivers. The table of §3.3.5 is one specification, call it Σ₀; **(BCG-AL) and (BCG-AA) above are both about Σ₀**. The short note's (BCG_{1/5}) is another — a single fixed window c, r ≥ n/5 at every class, and since its window and Σ₀'s differ (at n ≡ 11 (mod 12) Σ₀'s balance point sits near c/n ≈ 0.134, outside c ≥ n/5), neither implies the other. Nothing in clauses 1–4 depends on Σ₀'s particular numbers except through the table.
- **The quantifier Q** is *all sufficiently large n* (AL) or *all n outside a set of O(x/(log x)^A) up to x, for every A* (AA). AL implies AA for every specification at once, since a finite exceptional set satisfies every such bound.

Three consequences, which are how the rest of the document uses (BCG):

1. **Every conditional result is proved pointwise**, as *W_Σ(n) ⟹ (conclusion at n)*, and only then quantified. The quantifier is bookkeeping: the same pointwise argument yields the AL statement under (BCG-AL) and the AA statement under (BCG-AA), and a statement whose quantifier is not named is not yet a statement.
2. **The arithmetic half is one argument with Σ as a parameter.** At a witness, the configuration's density is the minimum of a few polynomials in the class share x (the intra term F·x², the foreign term η·y², the cross terms), and clause 2 places x in Σ's window. The lower bound "density ≥ δ_Σ(n)" is the minimum of those polynomials over the window, which depends on Σ only through (F, d, window). Σ₀'s ceilings of §3.3.5 are that bound evaluated at Σ₀'s table; another table is the same proof with different entries. This is why clause 2 is stated as a window and only *equivalently* as δ ≥ (1 − ε)·δ₀(n): the δ form would put the conclusion into the hypothesis.
3. **Comparisons between routes are comparisons of tables.** The (BH-SW) route below selects its own (F, d) per class; that it agrees with Σ₀ at all six cells is a finite comparison of two specifications, checkable as such.

The Lean side follows the same split (`lean/BCG.lean`): a specification is a predicate `W : ℕ → Prop`, the quantifier is a filter (`atTop` for AL, `almostAll` for AA), the hypothesis is `Hyp W L`, and a pointwise result lifts to either quantifier by one lemma. Point 1 and the note's specification are in place there. For point 2, `lean/Sigma.lean` proves the window lemma and the balance point for arbitrary (F, η, window), shows that the window form of clause 2 and the δ ≥ (1 − ε)·δ₀ form correspond for every (F, η), and recovers §3.3.5's cap column as the generic cap at Σ₀'s table; point 3's six-cell agreement is a `decide` there. `lean/SigmaHalf.lean` then assembles point 2 for Σ₀: for any regular class specification, a witness at n gives an admissible configuration with SAFE ≥ (target − O(1/n))·C(n,2), cross terms included, and the theorem for Σ₀ is that statement lifted through either quantifier — the same proof under (BCG-AL) and (BCG-AA), with Σ₀ entering only as the table it is given. With Part E taken as a named hypothesis (that the configuration is realised by an Oliver group), the same proof gives the μ\* statement in both strengths. For Σ₀'s cells Part E is itself proved (`lean/PartE1.lean` for F = 1, `lean/PartEF.lean` for the fused cells via the entangled generator), so Σ₀'s floor rests only on the quantified witness hypothesis, in either strength.

**The two variants have different status, and the difference is the point of stating both.**

**(BCG-AL) is believed, and is implied by no fixed Bateman–Horn system.** The empirical case is overwhelming — §§3.7–3.8's computations find representations at every n tested and counts that agree with the singular-series prediction to the percent — but belief is not the issue. Each n presents its *own* prime-tuple system, and passing from "each system has infinitely many solutions" to "every large n has one" requires control uniform across the family, which no fixed-system conjecture provides; and **Friedlander–Granville** shows that uniformity in Hardy–Littlewood-type statements cannot be assumed freely (`parametric-hardy-littlewood.md` §4.3 says exactly which uniformity fails, and why it is not the one (BCG-AL) needs). So (BCG-AL) is not a corollary of Bateman–Horn, however strong the numerics; it is a statement of the same genus as Goldbach, believed on the same kind of evidence and open for the same reason.

**(BCG-AA) is implied by a fixed system.** Dropping to almost all n removes the uniformity demand — an exceptional set of density zero absorbs precisely the n where the individual system misbehaves — and what remains is a Bateman–Horn statement for the finitely many pair systems {Q, dQ + 1} with d ∈ {2, 4, 6, 12}, plus Siegel–Walfisz uniformity to polylogarithmic moduli. Call that package **(BH-SW)**. Then

> **(BH-SW) ⟹ (BCG-AA)** — *a result of the companion note, read once independently, whose standing is set out at §6.9(e); the (AL)/(AA) split above does not depend on it.* The implication is cell by cell: the (F, d) assignment that the circle-method route selects at each residue class agrees with clause 3's table at all six cells — (1, 2) at n ≡ 0, 4, 6, 10; (1, 6) at 2, 8; (2, 2) at 1, 9; (2, 4) at 3, 7; (2, 6) at 5; **(4, 6) at 11**, the load-bearing one. The route is worked out in `bcp-to-floor.md`; the agreement is not approximate and not up to constants, and the analytic side has no access to the shape space that produced clause 3.

**Which variant a downstream statement needs is not a detail.** The finite half of §5's floor conjecture needs neither. The asymptotic half comes in two forms, and they take different inputs: *for all large n* needs (BCG-AL) and is therefore no easier than Goldbach; *for almost all n* needs only (BCG-AA), and is therefore a theorem modulo a fixed prime-tuple conjecture. Every conditional claim in this document should name which one it is using, and the ones that say only "(BCG)" are errors of statement.

Several things about the statement have been settled elsewhere in this document and should be read into it.

#### 3.5.4 What the four clauses rest on

*(Shape, balance, efficiency, coherence — and deliberately nothing on c; see the box under the statement.)*

*Why d runs exactly to 12.* The table below is the **local-solubility** statement for the two- and three-part shapes, i.e. F = 1 and F = 2; the F = 4 cells are read off §3.3.4a instead, which computes η at each (class, F) directly, and they need only d = 2 and d = 6. Every permitted d is even, since q is odd and r = dq + 1 must be an odd prime, and every permitted d has all its prime factors in {2, 3}, which is what confines the local analysis to ℓ ≤ 3 (§3.3, and the leading-coefficient caveat there: a d with a larger prime factor would open a degeneration channel at that prime, as d = 6 already does at ℓ = 3 when 3 | n − 1). Writing d = 2e, the leading 2 makes r odd, the 2 in e fixes n mod 4 — through the halving in c = (n − r)/2, which is why the second factor of 2 appears only in the odd case — and the 3 in e fixes n mod 3. Hence e | 6 and **d ≤ 12**, with the admissible d by class:

| n mod 12 (at F ≤ 2) | 0 | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 | 11 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| admissible d | all | 2 | 6, 12 | 4, 12 | 2, 4 | 6 | all | 4 | 6, 12 | 2, 6 | 2, 4 | 12 |

The efficiencies η = 2/d this yields are exactly the η column of §3.3's ceiling table: d = 2 gives η = 1 at n ≡ 1, 9 (mod 12) and at the unobstructed even classes, d = 4 gives η = 1/2 at n ≡ 3, 7 (mod 12), d = 6 gives η = 1/3 at 5 and at the even classes 2 and 8, and d = 12 gives η = 1/6 at 11 **under F = 2** — the two tables being the same fact read from the two ends. At the one class where F = 4 attains the ceiling — n ≡ 11 (mod 12) — the relevant η is §3.3.4a's and the d it calls for is 6. So d = 4 covers n ≡ 3, 7 (mod 12), and d = 12 survives in clause 3's list only as the F = 2 value at class 11, which the F = 4 optimum supersedes.

Every class has at least one admissible d, so **(BCG) is locally soluble at every n** — local solubility is a property of the clauses and is common to both variants —, and by §3.3's uniform bound its singular series is bounded below by an absolute constant rather than merely being positive. What is unproven is existence, not local solubility.

*Why the list and the ceilings are keyed alike, at mod 12 — and in what sense that is not a coincidence.* These are **different questions**: the admissible-d table above is about **local solubility**, which systems are not identically obstructed, decided by ℓ = 2 and ℓ = 3; the ceiling table of §3.3 is about **which rung is reachable**, which turns on the 2-adic structure of r − 1 and on F. They answer at the same modulus — at F = 2 reachability depends on n only mod 4, and the mod-8 condition at F = 4 is constant on the mod-12 class (§3.3.4). (BCG) quantifies over local solubility, with condition 2 absorbing reachability.

**The alignment is now known to be more than an accident of these two tables** (§6.9(b)): a third derivation with no access to either — solving the congruence for a circle-method window, using only conditions on `r − 1`'s divisor structure — selects the same (F, d) at every one of the twelve classes (at classes 2 and 8 as one of two tied optima; §6.9(b)). Three routes agreeing cell by cell is evidence that the mod-12 keying belongs to the arithmetic of `r = dQ + 1` rather than to any one construction.

**The gotcha survives that, in weakened form, and is worth keeping.** What is now supported is that *these* assignments coincide; what is still unsupported is transferring an arbitrary fact from one table to the other because "both are mod 12". Nothing above says a wider shape space would keep them aligned — and the shape space has already been wrong once in the permissive direction (`pending-checks.md` A24).

*What c mod 4 does, given that (BCG) imposes nothing on it.* It steers, per §3.3.4a: **at F = 2, c mod 4 chooses between two reachable r mod 8; at F = 4, 4c ≡ 4 (mod 8) for every odd c, so c mod 4 is free and inert.** That is the whole of its role — a parameter to be chosen, never a condition to be met. With clause 3's values, **d ∈ {2, 4, 6, 12} suffices to attain every ceiling**; larger d describe alternatives rather than requirements.

*(BCG) is not of Goldbach type alone.* n = c + r with both prime is Goldbach-like; r = dq + 1 with both prime is a Sophie Germain condition, independently twin-prime-hard. Neither implies the other and (BCG) demands both on the same variable, in both variants. Nor is it implied by Chowla, or Chowla by it — §3.6 places (BCG-AL) as the **θ = 1 endpoint** of the shifted-prime ladder, which is a scale on which the current unconditional value is 0.679.

#### 3.5.5 What this means for the framework

**What this means for the framework.** The ladder's conditional results should be read as conditional on a *parametric* hypothesis of Goldbach type, not on Bateman–Horn. The distinction matters in two places. It explains why §3.4's window analysis is needed at all: for a fixed system one would simply count solutions up to X, whereas here the solutions live in a window proportional to n and one must check that the window does not shrink. And it explains why §6's covering formulation is the right shape — a disjunction over a finite family of parametric systems is exactly what a lower bound on μ\* can deliver, and is strictly weaker than any single system's solvability.

#### 3.5.6 Which families are polynomial in q, and which are not

**The shapes of §6 already link their parts, so linkage is not what distinguishes the fallback families.** §3.3's system is three conditions in *one* variable — f₁(r) = r, f₂(r) = (r−1)/2, f₃(r) = (n−r)/2 — because c is determined by r and n; the coprimality budget and the distinct-foreign-prime rule are inter-part constraints too. What varies between families is not whether the parts are linked but **the degree of the system in its natural variable**, and for the fallback families that variable is the top prime q rather than a block size. `count_check.py --dq D` already scans this way: r = Dq + 1 and c = h − (D/K)q.

Write a foreign block's twist as t = q^e and its cofactor as u = (r − 1)/t. The gate orb(r, t) ≥ B forces **t ≥ B/r ≥ δn/2**, hence **u ≤ 2/δ** and **q ≥ (δn/2)^{1/e}**. Three regimes follow, and they are genuinely different objects:

| regime | r as a function of q | supply of admissible r near δn | standing |
|---|---|---|---|
| **e = 1** | r = uq + 1, **linear** | positive density | an ordinary parametric family, no different from S3's |
| **e ≥ 2 fixed** | r = u·q^e + 1, degree e | ~N^{1/e} up to N, so **density zero** | still Bateman–Horn, but available at almost no n |
| **q fixed, e varying** (in practice q = 2) | r = u·2^e + 1, **exponential** | — | **outside Bateman–Horn**: no polynomial to apply it to |

> **The middle column is where the reasoning is easy to get wrong, so it is worth stating carefully.** The density-zero claim is *not* that n must be of the form u·q^e — n is given, not constructed. It is that the primes with r − 1 = u·q^e and u bounded are themselves sparse, about N^{1/e} up to N, so the chance that one lands in the window near δn is about n^{1/e−1} → 0. The sparsity is in the **supply of foreign blocks**, not in n, and the two would suggest different repairs.

**This is the polynomial-versus-exponential line that Jones–Zvonkin draw explicitly** and that `literature-findings.md` item 14 asks us to draw: their Mersenne-like families are outside the conjecture's scope for exactly the reason the third row is. Ours coincides with the **Fermat** branch of §3.3.2, r − 1 = 2^a, which is also where the q-pinning of `enumeration-proof.md` Part E″ goes vacuous — a modulus of 2 constrains nothing. So the two escapes are one phenomenon seen twice: the family stops being polynomial in q.

**Consequence for how the collapse is certified — and how far that consequence reaches.** A family whose members are available at a density-zero set of n cannot be dispatched by a *per-shape* argument, because at the sparse n where it *is* available it may well be the optimum. That is why `enumeration-proof.md` Part E′ certifies the collapse per n rather than per shape. **What the per-shape route cannot do, a per-density one can:** Part E‴'s Theorem E.5 bounds the SAFE score of *every* fallback configuration, whatever its shape and however sparse its supply, by C(n,2)/25 — so above that density the collapse needs neither a shape analysis nor a certificate. The sparsity discussed here is why the intermediate attempts failed, not an obstruction to the statement that closed it: **a bound on the value is available where a bound on the supply is not.**

### 3.6 What the conjectures give: the shifted-prime ladder, and effectivity

*Framing.* In the vocabulary of `orbital-evasiveness-notes.md` §12.1, the rungs of this section are bounds on **exponent constants**. A rung n^{1+θ} gives log μ\*/log C(n,2) ≥ (1 + θ)/2: AL-exp for the "all large n" rows and AA-exp for the "almost all" rows. So unconditionally AL-exp ≥ 5/8 (θ = 1/4) and AA-exp ≥ 0.8395 (θ = 0.679). **AA-exp = 1** follows from any rung giving every θ < 1 for almost all n: Elliott–Halberstam, or, with a far weaker dependency, the claimed PD(1) law or Bhargava's narrower route (both rows below, both **unrefereed**). Every rung with θ < 1 leaves the **coefficient** constants at 0, these included. Each gives n^{2−ε}, consistent with C(n,2)/log n. PD(1) cannot do better: a random integer has a prime factor above x^θ with positive probability for every θ < 1, but one of size x/d, d bounded, only with probability tending to 0. (BCG) is where they become positive: it is the θ = 1 endpoint below, and more, since it asks for a linear-sized prime factor. Combined with the unconditional upper row there (ess lim sup δ ≤ C_i), (BCG) gives exact equality of the coefficient constants, which `orbital-evasiveness-notes.md` §12 tabulates.

**The route's strength is a single parameter.** The efficiency condition — that r − 1 carry a large prime-power divisor — is what couples this framework to the literature on shifted primes, and the coupling reduces to one exponent. Write θ for what can be guaranteed in P(r − 1) > r^θ. The foreign block then contributes qr ≥ r^{1+θ}, and with r of order n the family delivers roughly **n^{1+θ}**. Every result in this area is a value of θ:

| input on shifted primes | θ | quantifier | edge bound | who proved / conjectured it | who connected it to this framework |
|---|---|---|---|---|---|
| Bombieri–Vinogradov | 1/4 | all large n | n^{5/4+o(1)} | Bombieri, A. I. Vinogradov (1965); Shparlinski's Lemma 6, cited to Iwaniec–Kowalski Thm 17.1 | **Shparlinski**, Thm 1 (2014) — unconditional, matching BBKN's ERH bound without ERH |
| Chowla-type | 1/2 | all large n | n^{3/2−ε} | conjectural: Chowla, *J. Indian Math. Soc.* 1 (1934), in BBKN's form p(m) = O(m^{1+ε}) (their Conj. 1.1) | **BBKN**, Thm 1.4(a) |
| Baker–Harman supply at γ = 1/2 | 1/2 | **almost all** n — all but O((log x)⁴) | c·n^{3/2}, **unconditional** | Baker–Harman | **Shparlinski**, Cor. 4 (2014) — Thm 2 at γ = 1/2 ≤ α |
| Baker–Harman, positive relative density | 0.677, now **0.679** | **almost all** n | n^{1.677} | Baker–Harman; 0.679 by **Runbo Li**, arXiv:2508.18285 (2025) — *his abstract states 0.679 for infinitely many p, but the proof gives the positive proportion Shparlinski's Thm 2 consumes: its key inequality is Σ_{x^{0.679} ≤ p ≤ x+a} π(x; p, −a) log p > εx, and since a prime q ≤ x has at most one prime factor of q + a above x^{0.679}, contributing at most log(x + a), at least εx/log(x + a) ≫ x/log x primes q ≤ x have P(q + a) > q^{0.679}* | **Shparlinski**, Cor. 3 (2014); the 0.679 update is ours |
| Elliott–Halberstam, *via the level of distribution* | 1/2 − ε | all large n | n^{3/2−ε} | conjectural (Elliott–Halberstam) | **Shparlinski**, §5 remark (2014) — upgrading his own Thm 1 |
| Elliott–Halberstam, *via positive relative density* | → 1 | **almost all** n | n^{2−ε}, every ε > 0 | conjectural (Elliott–Halberstam) | **Shparlinski**, §5 remark (2014) — upgrading his own Thm 2 |
| *Conditional:* PD(1) law for p − 1 (Poisson–Dirichlet, parameter 1; not our θ), *via positive relative density* | every θ < 1 | **almost all** n | n^{2−ε}, every ε > 0 | **claimed**, OpenAI, *The Poisson–Dirichlet law for prime predecessors* (Sept 2026) — **unrefereed and unformalized** | ours: it would make the EH row above unconditional |
| *Conditional, narrower dependency:* p − 1 = crQ, r ≤ x^ε, Q > x^{0.9} prime, in a fixed class mod M, *via positive relative density* | every θ < 1 (θ = 1 − ε) | **almost all** n | n^{2−ε}, every ε > 0 | **claimed**, Bhargava, Hexagon 2610.00228v1 (Oct 2026), eq. (33)–(34): density ≫ ε/log Y, Y a fixed sieve cutoff — **unrefereed**; rests on PD Thm 3.1 only (via the Artin paper, OpenAI's Lemma 10.2 and Prop. 10.3), not on PD Thm 6.1 or the companion's transference theorems | ours: same consequence as the PD row, on half its dependencies |
| ERH | — | all large n | n^{5/4−ε} | conjectural | **BBKN**, Thm 1.4(b) — **superseded**: Shparlinski's Thm 1 reaches this unconditionally |

> **The conditional PD(1) row** (added 2026-10). The OpenAI paper claims the Ford–Konyagin–Luca conjecture: the normalised logarithms of the prime factors of p − 1, for p uniform among primes up to x, converge to PD(1) in every finite joint distribution (the 1 is the Poisson–Dirichlet parameter, not a shift or a θ). Its largest part has the Dickman law, so for every fixed θ < 1 a positive proportion 1 − ρ(1/θ) of primes have P⁺(p − 1) > (p − 1)^θ — Baker–Harman's statement at every θ < 1 — and Shparlinski's Thm 2 route gives n^{1+θ} for almost all n. *It does not reach the endpoint*: Ω(n²) needs bounded cofactor, θ = 1 − O(1/log p), a density-zero event outside any fixed-θ distributional law; and the all-large-n rows are untouched, since they need an additive representation of n, not a supply of primes. *Dependency chain*: PD Thm 1.1 ← PD Thms 3.1 and 6.1 ← the companion *Weighted dilation graphs* (Thms 3.5, 4.1, 5.1). *Status*: unrefereed and unformalized (A46 tracks the check). *The Bhargava row.* Bhargava (Hexagon 2610.00228v1, eq. (33)–(34)) gives ≫ (ε/log Y)·x/log x primes p ≡ u (mod M) with p − 1 = crQ, r ≤ x^ε, Q > x^{0.9} prime, at every fixed ε. That is positive relative density for P⁺(p − 1) > p^{1−ε−o(1)}, on **PD Thm 3.1 alone** (via the Artin paper, OpenAI's Lemma 10.2 and Prop. 10.3), not on PD Thm 6.1 or the companion's transference theorems. *It fits Shparlinski's Thm 2 exactly (A53.1):* Thm 2 uses its input only through cardinality; its shift is r − 1; a fixed class is a subset; r ≤ x^ε gives every α < 1 − ε; the dyadic count at x/8 gives c₀ = 1/8; Q is prime, the safe direction of `shparlinski-constants.md` §4.1. So n^{1+α} for almost all n at every fixed α < 1, conditional on unrefereed work. *Why the route stops short of (BCP)*: PD Thm 3.1's marks must divide p − 1's cofactor, which forces the cofactor to be at least about exp(K·L^{0.1}), so the marking weight vanishes on the bounded-cofactor set. **Everything else** — the structure of the proofs, what has been read, the full (BCP) obstruction, the rate this route gives (about n²·exp(−(log n)^{0.1+η}), our analysis), the p − a₀ question, reception and Lean status — is in `pd1-and-marked-type-ii.md`.

> **Two attributions are tracked here and they come apart, which is the point of the last two columns.** The arithmetic inputs are not ours and are not new; what varies is *who noticed that this framework consumes them*. BBKN state the θ = 1/2 and ERH rungs; Shparlinski isolates the max-min as a named function and supplies the unconditional 1/4 rung and the almost-all 0.677 rung; **ours are the 0.679 update, the observation that the whole picture is one parameter θ, and the identification of (BCG) as its θ = 1 endpoint.** A reader should see at a glance that the ladder is a survey with two original entries rather than a contribution.
>
> **One row is a trap.** The ERH rung is still quoted in some presentations as the state of the art for all large n; it is not, since Shparlinski's Theorem 1 reaches n^{5/4+o(1)} unconditionally. Any comparison against "the ERH bound" is against a superseded baseline.
>
> **Elliott–Halberstam supplies two rungs, not one, and neither exponent is attained.** Shparlinski's §5 remark has two independent consequences on opposite sides of the quantifier column: extending the averaging of the Bombieri–Vinogradov input up to z^{1−ε} raises his Theorem 1 from 5/4 to 3/2, for all large n; separately, allowing any α < 1 in his Theorem 2 raises 0.677 to 1, for almost all n. Both are approached rather than reached — E–H is quantified for any *fixed* ε > 0, so each application buys θ = 1/2 − ε/2 or α = 1 − ε, giving n^{3/2−ε} and n^{2−ε} for every ε. This is the same form BBKN's Chowla row carries, and the `+o(1)` in the unconditional n^{5/4+o(1)} does not offset it: that is the up-to-subpolynomial-loss convention, where the o(1) may be negative.
>
> **The θ = 1/2 rung has two independent conjectural paths, and Shparlinski says which is likely harder.** Chowla's route concerns *individual* progressions; E–H asks only for distribution on average, so the Chowla route may be the more difficult to establish. The rung is therefore better supported than a single conjectural row suggests, and 3/2-for-all-large-n is the more robust conjectural target — 2 − ε being available only in the almost-all regime.
>
> **The quantifier column is not decoration.** The strongest exponents all carry quantifier costs: 1.677 and its conditional 2 − ε hold for almost all n (exceptional set O(x^{0.354}(log x)⁴) unconditionally), and the **unconditional** 3/2 of Shparlinski's Cor. 4 carries O((log x)⁴). The conditional 3/2 rungs — Chowla (BBKN Thm 1.4(a): eventually evasive, no exceptional set) and E–H via Thm 1 — hold for all large n. On the *all large n* row the unconditional state of the art is 5/4. Omitting the quantifiers would mislead **in our favour**, which is worse than misleading against us.
>
> *Source checks, done 2026-11-28 against Shparlinski (arXiv:1304.0188) and BBKN (arXiv:1001.4829).* **θ = 1/4:** Shparlinski's Lemma 6 is a Bombieri–Vinogradov estimate cited to Iwaniec–Kowalski Thm 17.1, and his §5 traces the 5/4 to that theorem's z^{1/2+o(1)} averaging range — the attribution is his, not only our framing. **Chowla:** BBKN's Conjecture 1.1, p(m) = O(m^{1+ε}), cited to Chowla, *J. Indian Math. Soc.* 1 (1934) 1–3. **E–H forms:** §5 does write an exponent for the first rung — E–H "allows to replace 5/4 with 3/2" in Theorem 1, whose bounds are stated as n^{e+o(1)} — and for the second says only that any α < 1 may be taken in Theorem 2. n^{3/2+o(1)} and "n^{3/2−ε} for every fixed ε" are the same statement, so the table's form is a restatement, not an inference; the 2 − ε form of the second rung is the inference, read off Theorem 2 at γ = α = 1 − ε.
>
> *A rung deliberately not on the ladder — but the reason may not bind here.* Shparlinski notes stronger unconditional results of Bombieri–Friedlander–Iwaniec, Mikawa and Fouvry, and sets them aside: they constrain the residue classes a to which ψ(y, m, a) applies. That is a considered judgement about *his* formulation. **This framework only ever needs r ≡ 1 (mod Q)** — modulus varying and large, residue fixed at 1 — which is exactly the regime where those results beat Bombieri–Vinogradov, so the restriction he excludes them for is one we already satisfy. Whether that converts into a rung is open and is filed as a literature item (`pending-checks.md` T4); the realistic prize is the almost-all exponents rather than θ = 1, since bounded cofactor needs level → 1 and these reach 4/7.

Hypothesis (BCG-AL) of §3.5 is the **θ = 1 endpoint** of this ladder — more informative than calling it a barrier, since it places the hypothesis on a scale with a known current value rather than in a separate category.

**But "endpoint" is not "limit of the ladder", and the distance is larger than the θ column suggests.** E–H gives θ = 1 − ε for almost all n, for every fixed ε; (BCG-AL) differs in two ways. The quantifier is one (every large n, not almost all). The substantive one is the *kind* of statement: every rung asks for a prime factor of r − 1 of size r^θ, so the family delivers n^{2−ε} and no member delivers a **constant fraction** of n² — a bound of that form is consistent with n²/log n. (BCG-AL) instead asks for a prime factor of size (r − 1)/d with d ≤ 12, **linear in r**, which yields Ω(n²) with an explicit constant. A linear-sized prime factor is a Sophie Germain-type condition, independently twin-prime-hard, and strictly stronger than every rung rather than the limit of them. Pushing ε → 0 does not close this, so E–H is not "almost (BCG-AL)". *§6.7 runs the implication backwards and shows the gap is not an artefact of how (BCG) is stated:* a density floor δ₀ **forces** a shifted prime with a prime-power divisor at bounded cofactor, so the bounded-cofactor condition is not merely sufficient for a floor but necessary for one, and no rung with θ < 1 can supply it.

**The ceiling on the route is technological, not conjectural — and this distinguishes it from Chowla's 1/2.** Chowla's exponent is the value a *conjecture* buys; beating it means assuming something else. Baker–Harman's is the current output of a *method*, and the method's limit is a **level-of-distribution barrier**: results of this shape rest on Brun–Titchmarsh on average, i.e. on controlling primes in progressions to moduli beyond x^{1/2} — exactly the gap between Bombieri–Vinogradov and Elliott–Halberstam. The exponent moves whenever that control does, and it has: 0.677 became **0.679** on Maynard's triple-convolution estimates, in the lineage that took Bombieri–Friedlander–Iwaniec's x^{29/56} to Maynard's x^{11/21} and Lichtman's x^{17/32}. So θ → 1 is not a separate wish; it *is* level → 1, which is Elliott–Halberstam. *And there is a second, independent reason the ladder stops short of a constant, which §6.8(iv) sets out — though not the one it is natural to guess. The almost-all machinery that converts a set of shifted primes into a statement about almost all n runs on the set's **cardinality alone** (Balog–Sárközy), so thinning the input as θ → 1 costs a power of log x and not the argument. What is capped is the **companion**: that machinery certifies only a sub-linear prime factor in n − r, at any input density, so it yields n^{1+γ} with γ < 1 and never a constant fraction of n². So n^{2−ε} and Ω(n²) are not adjacent points on one scale.*

**It is the shifted-prime condition specifically that imposes this.** Binary Goldbach in the almost-all regime carries no such condition, which is why Montgomery–Vaughan settles it unconditionally with a power-saving exceptional set. Adding "and r − 1 has a large prime factor" couples the problem to primes in progressions to large moduli and puts it behind the barrier. The condition that buys the density is the same condition that caps the exponent.

> *Transferring the ladder needs no work, and the reason is a one-line domination.* θ is stated for the largest **prime** divisor of r − 1, while the efficiency η of §3.3 is built from the largest prime **power** divisor of the odd part, together with the 2-part. Those are different quantities, but they are ordered the convenient way: **the largest prime-power divisor is at least the largest prime divisor**, and if a prime q ≥ r^θ divides r − 1 then the q-part of r − 1 is at least q ≥ r^θ. So every rung above is a valid lower bound on this framework's quantity **verbatim**, with no transfer of proof and no loss. Nothing needs re-deriving in the prime-power setting, and (BCG-AL) is the θ = 1 endpoint without qualification.
>
> The same domination imports the *density* results in this area for free — statements of the form lim inf |{p ≤ x : P(p−1) ≥ p^c}| / π(x) ≥ 1 − c for c ≤ 1/2, and the improvements on them — since a lower bound on the largest prime divisor is a lower bound on the largest prime-power divisor. What the domination does **not** give is the converse: an upper bound on this framework's η does not follow from an upper bound on P(r − 1), so the ladder's *ceiling* arguments, and the level-of-distribution barrier below, are about the literature's quantity and are not automatically about ours.

**On effectivity.** Whichever rung is in play, the conjecture supplying it has no error term: Bateman–Horn and Hardy–Littlewood alike assert π_f(x) ~ (1/D)·𝔖(f)·∫₂^x dt/(log t)^k, a bare asymptotic with an ineffective implied constant. It says nothing about any specific n, so what is uncovered is not a middle interval that computation might close from below — it is everything above wherever the computation stops.

The conjectured square-root refinement π_f(x) = (1/D)·𝔖(f)·Li_k(x) + O_ε(x^{1/2+ε}) does not help, being the wrong shape: it bounds the *counting function up to x*, while the families need a representation at each individual n, and an exceptional n contributes O(1) to a count whose error term is a power of x. Nor is uniformity in n a free hypothesis — Friedlander and Granville showed that sufficiently uniform versions of Hardy–Littlewood-type conjectures are false outright.

**The natural next rung is an exceptional-set bound**, not because it would be better than an all-n statement — it would not — but because it is strictly weaker and is where progress on problems of this shape has historically come first. "All but O(x^θ) of n ≤ x admit a representation", for some θ < 1, is exactly the form Montgomery–Vaughan and then Pintz achieved for binary Goldbach, and results of that shape are sometimes effective. An effective one here, combined with verification up to N, would give an unconditional density statement about the ladder — which no amount of asymptotic Bateman–Horn can, at any rung.

**One consistency check worth recording.** The obstructions of §3.3 were derived there from the structure of r − 1 — which twists Lemma B′ permits. They also fall out of the singular series: 𝔖(n) vanishes precisely when ω(2) = 2 or ω(3) = 3, which is exactly n ≡ 3 (mod 4) or n ≡ 2 (mod 3). Two independent routes to the same obstructions.

**The ladder as gadgets: input, gadget, mechanism (Lean: `NTGadgets`).** Every row of the table above has the same three layers, and only the first changes from row to row.
- **The arithmetic input**, stated in number-theory language with a strength parameter:
  - *for the almost-all rows*, the shifted-prime count #{r ≤ z prime : P(r − 1) > r^α} ≥ B·z/(log z)^k. Shparlinski's form is k = 1, and Result A of `shparlinski-constants.md` §4 uses k > 1;
  - *for the all-large rows*, a Linnik bound: every coprime progression mod m has a prime ≤ C·m^L.
- **The gadget**, the combinatorial or sieve step:
  - *Shparlinski's Theorem 2 argument* turns the shifted-prime input at strength α into decompositions n = F·p + r with p, q ≥ c·n^γ, for every γ ≤ α with γ < 1. The exceptional set has at most C·x^{max(0, 2γ−1)}(log x)^{k+3} + C elements, so it has density zero.
  - *BBKN's two all-large routes* are proved in Lean (`NTGadgetsGen`), for arbitrary size functions. The *interval route* (their Lemma 5.1, under ERH) takes a prime in every coprime class mod m ≤ D(x) inside [x/4, x/2]. It gives p, q ≈ √D(n)/O(1) and r ≥ n/4, hence μ\*(n) ≥ n·Y(n)/8 for any admissible Y ≍ √D(n). With D ≍ √x/log²x this is n^{5/4}/log n. The *least-prime route* (their §5.4, under Chowla) takes the least prime ≤ C·m^L. A class a + pq·j mod pqt with j near t forces r ≥ pq(t − 3), so r is only about pq, not linear. With p, q ≍ n^{1/(2L)} (the gadget takes q > p) that gives μ\* ≫ n^{3/(2L)−ε} for 1 ≤ L < 2, which is n^{3/2−ε} at L = 1 + ε.
  - Bombieri–Vinogradov is not a Linnik bound, so Shparlinski's Theorem 1 (θ = 1/4) stays a separate row.
- **The mechanism**, which is the same for every row: a decomposition with F·p ≥ n/A and p ≥ P, q ≥ Q, r ≥ R, for any functions P, Q, R, gives μ\*(n) ≥ min{(n/A)·P/4, Q·R, R²/4, (n/A)·R}. This is BBKN's (5.1), m\* = Ω(min{p²k, pkr, qr}), with the constants written out. A polylog loss in s therefore passes straight through to the bound, and only the exponent statements discard it.

**Three levels, for plugging in at any precision** (Lean: `NTGadgetsGen`, `NTGadgetsExpo`).
- *Level 1, exact functions*: arbitrary size functions in, the literal bound out. Examples: μ\* ≥ n·Y(n)/8 from the interval input; μ\* ≥ min{(n/A)·s(n)/4, (n/A)^{1+α}, (n/A)²/4} for almost all n from the general Shparlinski gadget.
- *Level 2, exponents*:
  - an interval input with D(x) ≥ x^λ gives AL-exp ≥ (1 + λ/2)/2;
  - a least-prime input with exponent 1 ≤ L < 2 gives AL-exp ≥ 3/(4L);
  - a shifted-prime input at strength α gives AA-exp ≥ (1 + γ)/2 for every γ ≤ α with γ < 1, and AA-exp = 1 when every α < 1 is available.
- *Level 3, named rows*: each is a short proof from level 2. ERH gives 5/8; Chowla gives 3/4; Baker–Harman with Li gives 0.8395; E–H, the claimed PD(1) law or Bhargava's count give AA-exp = 1.

So the almost-all instances are one gadget applied at different α: Baker–Harman (0.677), Li (0.679), and every α < 1 from Elliott–Halberstam, the claimed PD(1) law (with B = 1 − ρ(1/α)) or Bhargava's count. The all-large instances are the two BBKN routes, each applied to its own input. In Lean the inputs are definitions, and the gadgets and the whole mechanism are proved. That includes the level-of-distribution route of Shparlinski's Thm 1 (`NTLevel.level_gadget`) and his Thm 2 sieve step, which is proved from Balog–Sárközy (`NTShparlinski`).

E–H enters as `NTLevel.HypEH`. It has two fields because the two rungs use two different consequences:
- **`level`** (level ϑ < 1) gives `row_eh_al`: n^{3/2−ε} for all large n, independent of the Chowla row;
- **`window`** (the shifted-prime count at every α < 1, by Baker–Harman's method) gives `row_eh_aa`: n^{2−ε} for almost all n.

`HypBV` gives `row_bv` (5/4). The PD(1) and Bhargava rows feed `window`-shaped inputs into the same almost-all theorem (`aa_ess_lim_one_shp`), and do not pass through E–H. For Bhargava this is formal (`NTBhargava`): his (33)–(34), as stated, are the hypothesis `HypBhargava33`, and `bhargava_window` proves the window input from them.

**The objects behind these rows** are in `decomposition-value.md`, a working note:
- the gadget value μ\*_dec, through which every row factors;
- the pair quantities Λ_∀, Λ_most and Λ_LP, which the all-large inputs bound, each with an availability cap n^{1/2+o(1)} proved without arithmetic input;
- rFirst, which the almost-all inputs bound.

The note's summary table says which input reaches which cap.

### 3.7 Empirical data on the existence of representations

*The conjectural apparatus of §3.6 is asymptotic and ineffective. What §5 actually needs at each n is not that apparatus but a finite check, and the finite check is cheap. This section is what that check returns; §3.8 is the finer question of whether the **number** of representations matches prediction.*

**The quantity §5 needs is computable directly and cheaply.** At each n it is not an asymptotic count of representations but the best density the families actually achieve — a sieve computation costing O(n/log n) against the n^2.9 of computing B(n). The asymmetry is what lets the floor be verified far past the range where μ\*(n) is known.

> *Verified* (`ladder_verify.py`), over every composite non-prime-power n in range — all residues, no eligibility filter — with **no value below 1/25**. *Current scan, complete to 10⁶: floor **0.04621 at n = 2759**, a margin of **1.16×** over 1/25. Requote from the scan rather than from here. Interim, corrected scoring: δ ≥ 0.0462 over n ≤ 10⁵, attained at n = 2759, margin 1.16 over 1/25.*

So the picture is not "computed below, conjectural above" with an unreachable band between. What is known, and how:

| | range | status |
|---|---|---|
| μ\*(n) known exactly | the computed table | computed |
| collapse B_refined = B_safe **proved** | **n ≤ 10⁶** | by theorem: Part E‴ caps the fallback branch at δ = 1/25 and the ladder clears 0.04621 unconditionally throughout, so no B(n) is computed anywhere in the argument |
| collapse B_refined = B_safe certified (independent route) | n ≤ 100,000 | computed from lower bounds (Part E″), at **every** composite non-prime-power value, **90,299 of 90,299 (100.00%)** — *confirmed unchanged by the post-repair rerun*; now corroboration rather than the proof |
| global floor δ ≥ 1/25 (scan value **175813/3804661 = 0.046209898…**) | n ≤ 10⁶ | computed (§5), from the four-family ladder alone |
| global floor δ ≥ 1/25 | n > 10⁶ | conjectural, ineffectively |

**Where the verification is hardest is a middle range, and it is bounded.** The lower envelope of achievable density does not fall away as n grows — it dips and then recovers. Minimum of δ(n) by decade, **exactly**, over all 921,265 rows of the completed table:

| n | rows | minimum δ | attained at | ladder's bound |
|---|---|---|---|---|
| [10², 10³) | 742 | 0.057034 | 527 | 0.05703 |
| **[10³, 10⁴)** | 7,913 | **0.046210** | **2759** | **0.04621** |
| [10⁴, 10⁵) | 81,580 | 0.058290 | 22139 | 0.05829 |
| [10⁵, 10⁶] | 830,967 | 0.063906 | 118703 | 0.06391 |

> **The last column is the ladder's lower bound from the 44,091-entry worklist scan, and it agrees at every decade minimum, to every digit it printed.** That is a stronger statement than either artefact makes alone: the ladder is not merely a valid bound but is **tight at exactly the n where tightness matters**, the decade minimisers. The two are independent — one scores four explicit families and takes a maximum, the other enumerates the shape space — so the agreement is a cross-check and not a restatement. *(Both figures moved on the corrected scoring: the pre-correction scan reported 0.04574 at n = 1817, a row that now scores ≥ 0.0594.)*

The dip is one decade wide and the recovery is monotone on both sides.

> **The worklist is an even split between the two extremal classes, which is the mod-24 prediction landing hard.** Of the 44,091 entries, **21,711 (49.2%) are n ≡ 11 (mod 24) and 22,378 (50.8%) are n ≡ 23**, with 2 spread across the other residues. Those two classes share a ceiling (§3.3.5), and the split is as even as one could ask for. It is worth remembering what a worklist thresholded at a class ceiling can and cannot show: the earlier list, cut at 0.050510, was 99.92% class 23 — not because class 23 is worse but because that number *was* class 23's ceiling under the older unfused reading (it is cap₄(1/6), not cap₂(1/6)), so it appeared on merely falling short while class 11 had to fall 25% below a higher one. **A residue's prominence in a worklist is a fact about the threshold, not about the residue.**

> **The families are not underperforming at the extremal classes.** The per-class min-ratio column of the scan, keyed mod 12, puts n ≡ 11 at **0.644** of its cap, against a spread from **0.471** (n ≡ 0, at n = 72) to **0.693** (n ≡ 5) across all twelve on the exact table (class 4 at 0.497, n = 1192; the older 0.327 at n = 688 was a ladder figure). The lowest-cap class is mid-range in *relative* shortfall, and the even classes fall proportionally further from their caps. So the low absolute floor at n ≡ 23 comes from its cap being lowest, not from a family the ladder is missing there — which is the check worth running whenever a class dominates the low tail.

> **The per-class diagnostic saturates early, so extending N does not test it further.** Every one of the twelve per-class minima is attained below n = 6,150, and nine of them below n = 2,200 — the extremes at n = 72 (class 0, ratio 0.471) and n = 6149 (class 5, 0.693), with class 11's at n = 2759. So the min-ratio spread stabilises within the first two decades of a six-decade scan. Read it as a statement about small n, and do not expect a wider scan to move it.

**The dip has a structural explanation, and it is the two engines handing over.** Below ~500 the multiplicative shapes are still plentiful — S1 at every prime power, S2 wherever the cofactor n/Q(n) is small, which is 54.8% of the table's winners below n = 400 — and they carry densities far above any additive ceiling. Above ~10⁴ the additive families have enough supply near their balance points to sit close to those ceilings. **In between, S1 and S2 have thinned but S3, S4 and the fused rungs — at F = 2 and F = 4 alike — have not yet saturated**, and the escapes of §4.3 are themselves at their least helpful. Every value that has ever set a running floor lies in this band, and the current global minimum sits inside it (**⟦REQUOTE-ON-EXTENSION⟧** for the list; the argmin n = 2759 is stable and no longer tagged).

So the uncovered region is not open-ended. It is a *finite* interval, roughly [500, 10⁴], where verification is most needed and has been done exhaustively — and above it the empirical trend runs toward the ceilings rather than away.

### 3.8 Empirical data on the density of representations: the prediction tested by counting

*The ceilings of §3.3 come from a singular series being **positive** — a solution exists near the balance point. The heuristic says more than that: it predicts a **count**. This section tests the count, at every residue mod 24, each at its own ceiling's balance point. `count_check.py`.*

**The system.** A foreign block r carries a twist of order t dividing r − 1, with efficiency η = 2t/(r−1) for odd t — so **η = 2/D exactly when r − 1 = D·t**. Taking t = q prime, the three forms are

> f₁ = q,  f₂ = D·q + 1 (= r),  f₃ = (n − 1 − D·q)/K (= c)

with K = 1 for the even family n = c + r of §3.1 and K = 2 for the odd family n = 2c + r of §3.2. A solution is a q making all three prime, with c in a window around x\*.

**Testing at the right centre is the whole point.** The count is taken over a window centred on x\*, and x\* = √η/(1 + k√η) equals the equal split 1/(k+1) **only at η = 1**. At the obstructed residues they diverge sharply — at (C, η = 1/6) the equal split sits 0.109 from x\* = 0.22474, more than twice the window half-width — so a window centred on the equal split covers a region that cannot reach the ceiling at all, and a count taken there says nothing about attainment. Each row below uses its own residue's x\*, taken from the table in §3.3 — including the **F** column, which is 4 at the residues **11 and 23** whose ceiling the F = 4 shape attains, and where the system is therefore c = (n − r)/4 rather than (n − r)/2 (rows 7 and 15 are tested at F = 4 as well, but that is no longer their ceiling's cell — see the footnote under the table). Those rows need the F = 4 optima rather than the F = 2 ones, which required extending `count_check.py` to fusion counts not dividing D, and turned up three defects in its local-factor computation, all inert at F ≤ 2 (`pending-checks.md` R9).

**How the prediction is computed.** The window has a fixed *relative* width, so the three log factors are not constant across it — at D = 12 the parameter q sweeps a factor of about 1.9 from one end to the other. The predicted count is therefore the integral of 𝔖(n)/(log q · log r · log c) across the window rather than its value at the midpoint. The two differ by well under a percent, and by more at larger D since log q ≈ log(n/(3D)) is smaller there, so nothing below turns on the choice; the integral is simply the quantity the heuristic actually predicts.

**Results.** Exhaustive over n ∈ [2×10⁵, 2.15×10⁵], ratio of actual count to predicted.

| n mod 24 | F | D | x\* | mean | sd |
|---|---|---|---|---|---|
| 0 | 1 | 2 | 0.50000 | 0.9867 | 0.157 |
| 4 | 1 | 2 | 0.50000 | 0.9975 | 0.147 |
| 6 | 1 | 2 | 0.50000 | 1.0141 | 0.151 |
| 10 | 1 | 2 | 0.50000 | 0.9954 | 0.164 |
| 12 | 1 | 2 | 0.50000 | 0.9876 | 0.149 |
| 16 | 1 | 2 | 0.50000 | 0.9915 | 0.147 |
| 18 | 1 | 2 | 0.50000 | 1.0055 | 0.155 |
| 22 | 1 | 2 | 0.50000 | 0.9970 | 0.163 |
| 2 | 1 | 6 | 0.36603 | 1.0442 | 0.172 |
| 8 | 1 | 6 | 0.36603 | 0.9971 | 0.174 |
| 14 | 1 | 6 | 0.36603 | 1.0422 | 0.173 |
| 20 | 1 | 6 | 0.36603 | 0.9983 | 0.176 |
| 1 | 2 | 2 | 0.29289 | 1.0066 | 0.089 |
| 9 | 2 | 2 | 0.29289 | 1.0228 | 0.097 |
| 13 | 2 | 2 | 0.29289 | 1.0065 | 0.092 |
| 21 | 2 | 2 | 0.29289 | 1.0198 | 0.097 |
| 3 | 2 | 4 | 0.25000 | 0.9354 | 0.143 |
| 19 | 2 | 4 | 0.25000 | 0.9030 | 0.134 |
| 7 † | 4 | 2 | 0.16667 | 1.0233 | 0.095 |
| 15 † | 4 | 2 | 0.16667 | 1.0197 | 0.090 |
| 5 | 2 | 6 | 0.22474 | 1.0068 | 0.121 |
| 17 | 2 | 6 | 0.22474 | 1.0056 | 0.123 |
| 11 | 4 | 6 | 0.13397 | 0.8977 | 0.110 |
| **23** | 4 | 6 | 0.13397 | 1.0625 | 0.109 |

**† Rows 7 and 15 test a cell that is no longer their ceiling's.** Under the current mod-12 keying those two classes take **F = 2 at η = 1/2**, cell (D, x\*) = (4, 0.25000), sharing the 1/8 row with 3 and 19; the (F, D, x\*) = (4, 2, 0.16667) tested here was their cell when cap₄(1) = 1/9 was read as their ceiling. The two measurements are sound as counts — the F = 4 system at those residues is a genuine Bateman–Horn system and its count matches — but they do not test those classes *at their own ceiling's balance point*, which is what the rest of the table does. Re-run them at (F, D, x\*) = (2, 4, 0.25000), in the `--parts` invocation below, and the qualification disappears.

```bash
# F = 1 and F = 2 rows (the even family and the three-part / fused rungs)
python3 count_check.py --nmin 200000 --nmax 215000 --maxn 99999999 \
        --residue R --modulus 24 --parts F+1 --dq D --centre X

# F = 4 rows: residues 11, 23 at (D, x*) = (6, 0.13397). Classes 7 and
# 15 have left this block -- they now take F = 2 at (D, x*) = (4, 0.25000) and
# belong in the --parts run above, alongside 3 and 19.
python3 count_check.py --nmin 200000 --nmax 215000 --maxn 99999999 \
        --residue R --modulus 24 --fc 4   --dq D --centre X
```

`--maxn 99999999` forces an exhaustive run; the default subsamples, which leaves the mean sound but the sd noisy. `--fc F` sets the fusion count directly and does not require F | D, which `--parts` cannot express.

> **Three gotchas, each of which produces a plausible wrong number rather than an error.**
>
> - **Pass `--centre` explicitly.** `XSTAR_BY_RESIDUE` is auto-selected whenever `--modulus 24` is given, so a run that *looks* correctly configured can silently take a balance point belonging to a different rung. Take the value from §3.3.5's x\* column for the residue being tested.
> - **The F column is part of the specification, not bookkeeping.** Testing a residue at the wrong F tests a system with nothing to do with its ceiling: at 11 and 23 the F = 2 reading wants d = 12 and the F = 4 reading wants d = 6, and both run without complaint.
> - **A regression suite over one parameter range does not certify another.** Three defects in the local-factor computation — an assumed F | D, a missing gcd(D,F)/F integrality factor, and an enumeration modulus not divisible by F/gcd(D,F) — are all inert at F ≤ 2 and left every F ≤ 2 row reproducing to four decimals. What caught them was brute-forcing the local densities directly inside the new range. Do that whenever the parameters move, in preference to re-running the rows whose answers are already known.

*Verification for the F = 4 rows:* the local density from the formula agrees with brute-force enumeration at every prime at every n tested, and the four rows converge two-sided to 1 with sd falling as n^{−1/2}.

**Every residue agrees to within a few percent, and no n in any band lacks a solution in its window.** The residual spread is finite-size: convergence is slow at a given n, and the largest deviations sit where the count is thinnest. Following the four extreme residues — **the two furthest above 1 and the two furthest below**, so that the convergence claim is not being tested only on the deviations that flatter it:

| | [2×10⁵, 2.15×10⁵] | [5×10⁵, 5.03×10⁵] | [10⁶, 1.003×10⁶] |
|---|---|---|---|
| n ≡ 11 (mod 24), F = 4, D = 6 | 0.8977 | 0.9964 | **0.9853** |
| n ≡ 23 (mod 24), F = 4, D = 6 | 1.0625 | 0.9691 | **0.9924** |
| n ≡ 19 (mod 24), D = 4 | 0.9030 | 1.0045 | **0.9995** |
| n ≡ 3 (mod 24), D = 4 | 0.9354 | 0.9909 | **1.0247** |

with sd falling like n^{−1/2} throughout — 0.146 → 0.103 → 0.092 on the D = 4 rows. **The deviation is two-sided, not one-sided**, which is what the finite-size reading predicts and what a wrong singular series would not produce: a mis-specified system would drift consistently in one direction rather than converging from both.

> **Why the log factors are the actual polynomial values.** `_density_integral` evaluates 1/(log q · log r · log c) at r = Dq + 1 and c = (n−1)/K − (D/K)q, integrating across the window — not 1/log³ of a common variable. That is the refinement Jones–Zvonkin found necessary for agreement at their precision, and at our range it is not optional: log n runs 12 to 14 here, so an additive constant inside a log is a percent-level effect and three of them compound. The singular series is likewise computed from the true root count of the system mod p (`roots_mod`), not from a generic form. Slow approach to an asymptotic constant is ordinary here; π(x) − li(x) is the standard caution against over-reading a one-sided gap at fixed size.

**The obstruction predictions hold in the other direction too.** Where the singular series vanishes the count must be zero, and it is: at n ≡ 23 (mod 24) the full-efficiency system (D = 2) vanishes identically, 834 of 834 values in a test band, with zero observed solutions at every one. Likewise n ≡ 1 (mod 12) at D ≥ 4, for two different reasons: at D = 4 and 12, h = (n−1)/2 is even and so is (D/2)q, so c would have to be even; at D = 6, c is odd but r = 6q + 1 ≡ 1 (mod 3) puts 3 | n − r, so 3 | c — the ℓ = 3 obstruction rather than the 2-adic one. So §3.3's local analysis is confirmed from the counting side as well as from the root analysis.

*No extra congruence on c is needed at either rung* (§3.2.3). The arithmetic is worth recording as a *consequence*, since it is easy to mistake for a condition: at n ≡ 11 (mod 24) the rung is F = 4 with r = 6qᵉ + 1 (D = 6, §3.3), and c = (n − r)/4. Since n ≡ 3 (mod 8), an odd c needs n − r ≡ 4 (mod 8), i.e. r ≡ 7 (mod 8), i.e. 6qᵉ ≡ 6 (mod 8), which pins **qᵉ ≡ 1 (mod 4)** — matching the r ≡ 7 (mod 24) of §3.3. So a congruence does appear, on the twist prime power rather than on c — and nothing breaks if it fails, since c may instead be a power of 2. **Gotcha: this is the shape of inference that has repeatedly been read backwards.** The residue keying comes from the foreign block's r − 1 alone (§3.3.4a); a c-congruence appearing downstream of it is an artifact of the parametrisation.

> **A local obstruction indexed by the twist prime.** Distinct from the above. In the weaker system c prime, r = n − 2c prime, r ≡ 1 (mod q), the congruence pins c to the single class (n−1)/2 (mod q); when that class is 0 the family is empty, since q | c forces c = q. It fires for one n in q. Verified: observed count 0 at every such n. It belongs in §3.3's inventory alongside ℓ = 2 and ℓ = 3, being an obstruction indexed by the twist prime rather than by a fixed small prime.
>
> *It cannot obstruct the family, and that is a triviality rather than an observation.* Read the condition the other way round: at a fixed n the degenerate q are exactly the **prime divisors of (n−1)/2**, of which there are ω((n−1)/2) ≤ log₂ n — measured over odd n ∈ [10⁴, 4·10⁴], mean 2.56 and maximum 5. Every other prime is non-degenerate, so the obstruction removes O(log n) candidates from an unbounded supply. What is *not* settled by that is whether some non-degenerate q also has supply near the balance point and an efficiency worth having; that is the parametric question of §3.5 and Hypothesis (BCG), not a separate obstruction.

**What this establishes.** The local analysis and the singular series are confirmed at every residue mod 24 — finer than the mod-12 law now requires, so the agreement across each pair {a, a+12} is itself a check on the rekey — in both families, each at the balance point its own ceiling is derived from (with the two † rows the exception noted under the table) — the count matches, and the vanishing predictions vanish. It says nothing about §3.5's global question, whether solutions exist for *every* large n, which is where the conjecture lives. What it removes is the possibility that the constants are right but the model is wrong.

## 4. The remaining configurations (S1, S2, S6–S10, and the escapes): what survives asymptotically

*§3 handles the configurations that carry the asymptotics — S3 for even n, and **S7 at F = 2** for odd n, which dominates S4 at every c (§3.2.3). This section covers everything else in the census, and the subsections are numbered to the three fates: **§4.1** fate (i), S1 and S2, the multiplicative engine, which thins; **§4.2** fate (ii), S6, present but supply-limited; **§4.3** the shapes effective at only O(n/log n) values — the escape routes and S7 at F ≥ 3 at odd n, fate (iii), and S5, fate (ii) by §4.5's table but counted there because its effective set is of escape type. **§4.4** collects what is excluded by theorem, and **§4.5** draws the conclusion.*

> **Three fates, and they are different.** A configuration can (i) require a condition on n of density zero, so it *thins*; (ii) remain available at a positive density of n but be beaten by a better shape, so it *stops winning*; or (iii) remain available while reaching only a vanishing proportion of n. The distinction matters because (i) and (iii) both remove a shape from the asymptotic picture while (ii) does not, and because a fate-(iii) shape can still be conspicuous at computed sizes when the vanishing is only logarithmic — which §4.3 shows is the case for all four escapes.

### 4.1 The multiplicative engine (S1 and S2): fate (i), it thins

*Both shapes of the multiplicative engine live or die on the same condition, and it is **not** ω(n) ≤ 2.* A fused class needs n = F·c with c a prime power — and, under the entangled construction, **F any integer** (§3.2.3): the block-permuting rotation and the full twist come from one generator, so nothing confines F to a prime power. Every non-prime-power n has such a decomposition, with c = Q(n) the largest prime-power divisor and F = n/Q(n); what the engine delivers there is δ_S2 = (Q(n) − 1)/(n − 1) ≈ 1/F (§2.1). So the engine's *reach* is not a divisibility pattern but a **bounded cofactor**: it clears a floor δ₀ exactly when n/Q(n) ≤ 1/δ₀, i.e. n ∈ ⋃_{F ≤ 1/δ₀} F·{prime powers}. ω(n) = 1 is **S1**, the trivial case at δ = 1; every other n is a candidate for **S2**, the fused family proper, with F small or not.

> **The earlier form of this paragraph read "F and c both prime powers, i.e. ω(n) ≤ 2", which is the pre-entangled condition and is false as a precondition.** The census (`enumeration-proof.md`, S2 row: *n = F·c with F > 1*) already carries the corrected reading; seven S2 winners in [6, 10⁶] have ω(n) = 3, all at F = 6 (§2.1's box), and 98,870 of the 288,726 ω(n) = 2 values in that range have n/Q(n) > 25, so S2 alone could not carry them over 1/25 — ω(n) = 2 is neither necessary nor sufficient. Where ω(n) = 2 is quoted below it is a *proxy* that tracks the bounded-cofactor share closely (both are 30–35% over most of the table) and was the variable measured before the correction; the bounded cofactor is the one the argument is about.

A bounded cofactor is a **density-zero condition**: ⋃_{F ≤ K} F·{prime powers} has at most K·π(N) + O(K√N) = O(K·N/log N) members below N, so its share falls like K/log N. The prime powers alone are O(N/log N). So S1 vanishes fastest, S2 next, and neither survives into the asymptotic picture.

**S1 is the cleanest instance of fate (i), and the most extreme.** At n = p^a the group AGL(1, n) is 2-transitive, so μ\*(n) = C(n,2) and δ = 1 — the maximum possible density, achieved on a set of density zero. It is kept in the census for the same reason one keeps the trivial group: the degenerate member of the family, not an exception to it. Its O(N/log N) count is, incidentally, the same order as the escapes of §4.3, though for a far more elementary reason. The tables skip prime powers because the answer is known, not because μ\* is undefined there.

**The rest of this subsection is about S2**, where the thinning is slower and has a second mechanism on top of it.

> *Verified, on the variable that matters and on the proxy.* Fraction of composite non-prime-power n with **n/Q(n) ≤ 25** — the values S2 alone can carry over 1/25 — by dyadic block: **65.8%** on [10³, 2·10³), 47.0% on [5·10³, 10⁴), 33.5% on [5·10⁴, 10⁵), 26.3% on [5·10⁵, 10⁶), 24.6% on [10⁶, 2·10⁶); at cofactor ≤ 16 the same blocks read 52.9 / 38.2 / 27.6 / 21.8 / 20.4%. The ω(n) = 2 proxy on the same blocks: 52.3 / 43.1 / 35.0 / 29.8 / 28.5% — it undercounts at small n (where composite F like 6 admit many values) and overcounts at large n (where an ω = 2 value's cofactor is usually too big to be worth anything), crossing near 5·10⁴.

**The prediction shows up in the table, on both of its halves.** Two forces act on the observed floor in opposite directions, and separating them is the point. Extending the range lowers it, since a wider range can only find weaker values. Adding configurations raises it, since B(n) is a maximum — so a shape-space correction lifts the whole curve at once. Over the contiguous range [6, 10⁶] the floor is **175813/3804661 = 0.046210 at n = 2759** (`2x653 + 1x1453*`); on the earlier 2,600-frontier table it was 0.048039 at n = 2183, and extending the range past 2759 lowered it exactly once, to the ladder's own global minimum, after which no value below 10⁶ came within 0.0018 of it. So the *within-table* floor moved up when the space was corrected and down when the range was extended, while the mechanism below — which is about which n the engines reach, not about how well they are scored — is unaffected. The thirds of the range behave as the argument requires:

| n | ω(n) = 2 share (proxy) | n/Q(n) ≤ 25 share | median cofactor n/Q(n) over ω = 2 | min density |
|---|---|---|---|---|
| [6, 333,334) | 33.9% | 32.1% | 9 | **0.04621** |
| [333,334, 666,667) | 30.6% | 27.3% | 9 | 0.06654 |
| [666,667, 10⁶] | 29.6% | 26.0% | 11 | 0.06679 |

*(On the 2,600-frontier table the same thirds read 64.9% / 53.6% / 50.1% for the ω(n) = 2 share and 4 / 5 / 7 for the cofactor, with the floor 0.04804 in the last third — the first third of the current table already sits below where that table ended.)*

Two effects, not one — and they are the same variable seen twice. The bounded-cofactor population thins, as predicted; and **among the values that remain, the cofactor n/Q(n) grows**, so the 1/F the multiplicative engine delivers shrinks even where the engine still wins. (The ω(n) = 2 share thins in step, as a proxy should.) n = 2759 = 31·89 illustrates the mechanism: ω(n) = 2, so a fused class exists, but only at F = 31, worth 1/31 ≈ 0.032 — which loses to `2x653 + 1x1453*` at 0.046210, itself foreign-bound at the boundary cofactor 12. n = 2183 = 37·59, the runner-up at 0.048039, is the same story one step up: F = 37 is worth 0.027 and `6x251 + 1x677*` beats it. (A three-class reading, 1297\* + 443 + 443, scores only 0.041107; the cyclic-layer fused count is what lifts 2183.) Both 2759 and 2183 are n ≡ 11 (mod 12), the doubly-obstructed class. *Learning:* a value outside that class once looked like the floor (n = 1817, n ≡ 5) only because cyclic-fused twists were cut by the block count; at the full twist it scores 0.091483 (`2x389 + 1x1039*`). The floor's residue class therefore tests the scoring as well as the arithmetic.

Two consequences, and both should temper how the computed range is read.

**The observed density floor should drift downward — and then stop.** Over [6, 10⁶] **28.4%** of the table has n/Q(n) ≤ 25 and S2 actually wins at **13.5%** (it won 34% at the 2,600 frontier and 16.5% at 159,027; the ω(n) = 2 proxy reads 31.3%, was 55.4%), so the engine whose reach thins like 1/log n is already serving one row in seven; the median density is 0.1713 (was 0.1994). The evidence is two-sided and worth keeping apart: *within* the exactly-computed range extension lowered the floor exactly as predicted — from 0.048039 at n = 2183 to 0.046210 at n = 2759 the moment the range passed 2759 — while shape-space repairs lifted it (to 0.045742 at n = 1817 under v4, to 0.048039 at 2183 under the entangled-generator correction), corrections to the scoring and not counter-observations. But past 2759 the drift *stopped*: no n in (2759, 10⁶] comes within 0.0018 of the floor, and the per-third minima rise (0.04621 / 0.06654 / 0.06679). That is the §5 recovery — the class-23 additive ceiling taking over as representations near the balance point become plentiful — showing through inside the exactly-computed range rather than only in the ladder's extrapolation of it.

### 4.2 S6: available at almost every even n, and dominated at all of them

**S6 — two outside blocks and no matching class.** Both parts are foreign primes, so n = r₁ + r₂ with r₁ ≠ r₂ odd primes: **S6 lives only at even n**, and it exists there whenever n has a Goldbach representation, i.e. conjecturally always. Its problem is never availability. Write the value with x = r₁/n and η_i the efficiency of each block:

> δ(x) = min( η₁x², η₂(1−x)², 2x(1−x) ),  maximised where x√η₁ = (1−x)√η₂.

**The efficiencies are a pair of integers, but the balance point is not free.** A single top prime q serves both blocks, so writing **r_i − 1 = 2·q^{a_i}·m_i with gcd(m_i, q) = 1**, the usable twist is q^{a_i} and

> **η_i = 1/m_i**,  and the free-balance formula 1/(√m₁ + √m₂)² is an upper bound only.

*(η_i verified against the definition η = orb(r, t)/C(r,2) at every r = 2q^a m + 1 with q ≤ 7, a ≤ 2, m ≤ 5.)* **The shared top prime fixes the share.** The sizes satisfy r₁/r₂ → (m₁/m₂)·q^{a₁−a₂}, so x is not a free variable, and the balance x√η₁ = (1−x)√η₂ would need q^{2(a₁−a₂)} = m₂/m₁. With gcd(m_i, q) = 1 that forces a₁ = a₂ and m₁ = m₂, i.e. r₁ = r₂, which distinct primes exclude. So **no S6 configuration sits at its balance point**, and its value is δ at the forced share:

| m | exponents | forced share x | δ (limit) | free-balance bound |
|---|---|---|---|---|
| (1,1) | a₁ ≠ a₂ (distinct primes) | ≤ 1/(1+q) ≤ 1/4 | **≤ 1/16** | 1/4 |
| (1,2) | a₁ = a₂ | 1/3 | **1/9** | 0.17157 |
| (1,3) | a₁ = a₂ | 1/4 | **1/16** | 0.13397 |

**The supremum over every (m₁, m₂, a₁ − a₂) is 1/9, at m = (1,2) with equal exponents** — the value `ladder-completeness.md` Proposition 2 proves by the same enumeration, and the only exceptions are the q = 2 pairs {3, 5} and {5, 7} at n < 30 (0.113 at n = 12 — a value of the continuous formula above; the exact orbit count there is 7/66 = 0.106, which is why the scan below ranks n = 56 first).

**The 1/9 family is locally obstructed down to an exponential set.** It is Q, 2Q + 1, 4Q + 1 with Q = q^a and n = 6Q + 2. Modulo 3, Q ≡ 1 kills 2Q + 1 and Q ≡ 2 kills 4Q + 1, so **q = 3**, and the family is r = 2·3^a + 1, 4·3^a + 1: n = 20 (a = 1), 56 (a = 2), 4376 (a = 6, the pair 1459, 2917), with a = 3, 4, 5 failing primality. That is an exponential family, **O(log N)** values up to N, outside Bateman–Horn's polynomial scope.

**What is plentiful caps at 1/16.** The best unobstructed family with a full Hardy–Littlewood supply is m = (1,3) — q, 2q + 1, 6q + 1, n = 8q + 2 — and its density tends to **1/16** (0.0639 at q = 5, 0.06251 at q = 1031). The m = (1,1) family is also capped at 1/16, by the forced share. And n = 8q + 2 ≡ 2q + 2 (mod 3), which is ≡ 2 (mod 3) only when q = 3, so at every other member **S3 is unobstructed and has cap 1/4**, four times S6's.

> **So S6's fate is (ii), and more sharply than for any other shape.** It is available at essentially every even n, but its true ceiling is **1/9, not S3's 1/4**: the shared top prime pins the share away from balance. The only family reaching 1/9 is the exponential q = 3 family above, and everything plentiful caps at 1/16 where S3 reaches 1/4. **The winning set is plausibly finite.**

> *Verified over the computed range.* Scanning every even n ≤ 1428 for the best two-foreign configuration: **703 values admit one, and none attains B(n)**. The maximum density reached is **0.11104** (n = 56, r = 19 + 37 at q = 3), against that n's B(n) = 203 — a ratio of 0.842, the closest S6 comes anywhere. The next best are n = 20 and n = 12. n = 56 and n = 20 are members of the q = 3 family 2·3^a + 1, 4·3^a + 1 that carries the 1/9 ceiling; n = 12 is the q = 2 pair {5, 7}. *(This supersedes the earlier report of one S6 winner at n = 1175; under the corrected shape space that n is won by the fused `2x233 + 1x709*` at B = 41,831. See `pending-checks.md` A7.)*

### 4.3 The escapes: O(n/log n), and why the log is the whole story

*§3.3 lists four routes by which an individual n exceeds its residue's ceiling. Each supplies a block whose size is a power of a fixed small prime; this section counts how many n they reach.*

*Throughout this section the counts are of **effectiveness** — the n at which a route lifts the value above its residue's ceiling — not of availability. For several of these shapes the two differ by a positive density; the closing paragraph on Romanov and Erdős is where that distinction is made precise.*

*Three of them are routes **within** families rather than families of their own, which is why they have no S-number; the fourth is S5, which is a census shape but is effective on the same kind of thin set and is counted with them:*

| route | the family it sits inside |
|---|---|
| c a power of 2, giving the two-part 2^a + r\* | **S3** at odd n |
| (r − 1)/2 or c a power of 3 | **S4 / S7 at F = 2** |
| r = 2^a·u + 1 with u a small odd prime power, the u = 1 case being a Fermat prime | **S5** — the whole shape, not a route inside it |
| a cyclic-layer-fused class of F = 3 or 5 blocks, **at odd n only** (even F is not an escape at either parity; odd F at *even* n is not one either — it is a ceiling-setting shape at n ≡ 2, 8 (mod 12), §3.3.5) | **S7 at F ≥ 3, odd F, odd n** |

*What they share is the mechanism, not the family: a block pinned to a power of a fixed small prime. That is also what bounds them, since it leaves O(1) choices per n.*

**The ceiling confines the block to a bounded ratio range.** Take the 2^a + r\* route, at a residue with ceiling δ₀. Its density is min(x², η(1−x)², 2x(1−x)) at x = 2^a/n, so reaching δ₀ needs **both** x² > δ₀ and η(1−x)² > δ₀, and since η ≤ 1 the second forces (1−x)² > δ₀. Hence

> **√δ₀ < x < 1 − √δ₀.**

The interval has ratio (1 − √δ₀)/√δ₀, which is largest at the smallest ceiling. At δ₀ = 7 − 4√3 = 0.071797, the smallest ceiling, the range is (0.2679, 0.7321) — ratio **2.73 < 4**, so it holds **at most two powers of 2**. (The old ceiling 0.050510 gave the wider range (0.2247, 0.7753) at ratio 3.45, so the conclusion held there too and is only strengthened.) At the unobstructed odd residues, δ₀ = 0.171573, the range is (0.4142, 0.5858) with ratio 1.41, holding at most one.

**Counting by a rather than by n.** Fix the block size 2^a and ask which n it can serve. The constraint above inverts to n ∈ (1.366·2^a, 3.732·2^a) at the current smallest ceiling. The count below is run instead on the **wider** interval n ∈ (1.290·2^a, 4.449·2^a), which is the inversion of the older, lower ceiling 0.050510 — deliberately, since a wider interval can only *over*-count and the bound is an upper bound. So r = n − 2^a runs over an interval of length at most 3.16·2^a, and the number of primes in it is at most, by Brun–Titchmarsh,

> 2·3.16·2^a / log(3.16·2^a)  ≤  (6.32/log 2)·2^a/a  for every a ≥ 1.

*The shape of the answer is visible before any care is taken.* Substituting x = 2^a turns the sum into a Riemann sum for an integral: da = dx/(x log 2) and the summand is x·log 2/log x, so the term times da is dx/log x, and the sum looks like **li(N)** — that is, N/log N. (Equivalently, parametrising by x = 2^{a/2} gives ∫x dx/log x, which u = x² returns to ∫du/log u.) This gets the order right and the constant wrong: because the sum runs over a geometric sequence rather than a continuum, S(A)/li(2^A) tends to about **1.38**, not to 1. So the picture is right and the bookkeeping still has to be done.

Summing over a ≤ A := ⌊log₂(N/1.290)⌋ needs care: there are A ≈ log₂N terms and the largest is already of order 2^A/A ≈ N/log N, so a term-by-term bound would only give O(N). What saves it is that the terms decay geometrically going down, so the sum is a constant multiple of its last term. Explicitly, split at m := ⌈log₂A⌉:

> **tail** Σ_{A−m < a ≤ A} 2^a/a ≤ (A−m)⁻¹ Σ_{a ≤ A} 2^a < 2^{A+1}/(A−m),
> **head** Σ_{a ≤ A−m} 2^a/a ≤ Σ_{a ≤ A−m} 2^a < 2^{A−m+1} ≤ 2^{A+1}/A,

the head bound using 2^m ≥ A. Adding,

> **Σ_{a ≤ A} 2^a/a < 2^{A+1}(1/(A−m) + 1/A) = (4 + o(1))·2^A/A.**

The head is crude — it throws away the 1/a entirely — but it is applied only where the geometric factor has already made the terms negligible, which is what makes the crudeness harmless. (The true ratio Σ/(2^A/A) tends to 2, so the constant 4 is safe with room.) With 2^A ≤ N/1.290 and A = log₂N − O(1),

> **#{n ≤ N reachable by this route} = O(N/log N),**

with an explicit constant of about 20 as bounded here (4·(6.32/log 2)·log 2/1.290 ≈ 19.6). The direct sum evaluates to ≈ 3.7·N/log N, so the bound is loose but unconditional.

The same argument covers the other three routes verbatim — powers of 3 instead of 2 (at most two in a ratio-3.45 window, at most one once the window's ratio is at most 3, i.e. once the ceiling is at least 1/16 — which every class ceiling is), and for the S5 route the block r = 2^a·u + 1 is pinned to a power of 2 times one of five small u, so the same geometric-sequence count applies with a constant factor of five. **So every escape reaches a vanishing proportion of n, and the asymptotic constants of §5 stand.**

**But the vanishing is logarithmic, which is why they are conspicuous at computed sizes.** Measured against the ceilings (now keyed mod 12), the fraction of odd n whose ceiling the route exceeds:

| n ≈ | 1.3×10⁴ | 1.0×10⁵ | 1.0×10⁶ |
|---|---|---|---|
| 2-power route | 3.73% | 2.20% | 1.20% |
| 3-power route | 2.48% | 1.00% | 0.00% |

Both fall, consistent with the O(1/log n) bound and if anything faster — the 3-power route is already empty by 10⁶, since at every class ceiling (all ≥ 7 − 4√3 > 1/16) the window has ratio below 3 and so admits at most one power of 3, and usually none.

**Availability and effectiveness are different quantities, and only the second thins.** A route being *available* — some 2^a + r\* representation existing at all — is a much weaker condition than its reaching the ceiling, and it does not thin: Romanov (1934) gives {2^k + p} positive lower density, and Erdős (1950) gives a positive density of odd n with no such representation, so availability sits at 86–99% of odd n and stays there, bounded away from both 0 and 1 with the limiting density itself unsettled. What the count above measures is effectiveness, and that is what the ceiling analysis needs.

*This is the source of the census's one existence/winning gap of positive density.* The 2^a + r\* route is S3 at odd n, so S3 **exists** on all even n plus a positive proportion of odd n, while **winning** on the even half alone — the odd instances are available almost everywhere and effective almost nowhere. Every other gap in that column is a difference of rate rather than of density.

**None of this moves §5's floor**, and the reason is general: every escape *raises* δ(n), a floor is a minimum over n, so a route lifting some values above their ceiling cannot lower it however common it is. What the escapes change is the reading of the ceiling table — δ₀ is what the *balanced* shape guarantees at that residue, not a bound on what any shape achieves there.

### 4.4 What is left over

**S8 and S10 are excluded by theorem, not by rarity** — D1 and the twist-collapse of D2q respectively; they cannot occur at any n, so they have no asymptotics. **S9 is different: it occurs, and is dominated.** Lemma D2 bounds any configuration containing a fused outside class by n·min(F,r)/2 ≤ n^{3/2}/2, so its density is O(n^{−1/2}) and it loses to every shape with density bounded below — a fate of kind (ii), and the most decisive instance of it in the census, since the margin grows like √n rather than resting on a comparison of constants.

**S7 at F ≥ 3** is an escape rather than a carrier **only in two of its three regimes**, and §4.3 counts those with the other routes at O(n/log n). The parity structure is what decides which: at **odd n with odd F**, F·c even forces c to be a power of 2, leaving O(log n) choices per n — an escape. At **even n with odd F** the supply is a full Hardy–Littlewood system and F = 3 ties S3 for the ceiling at n ≡ 2, 8 (mod 12), so that regime is a **carrier on those two classes** and wins a positive proportion of all n. At **even F** the shape is the odd-n ceiling-setter at n ≡ 11 (mod 12). **S7 at F = 2 is a different matter entirely** — it is the odd-n fused rung and carries 5/12 of all n; it is listed under §4.5's live shares, not here.

**S5** is a census shape but behaves as an escape, for a reason on the other side of the configuration: top-layer fusion forces q = 2, so the foreign efficiency is 1/u with u the odd part of r − 1, and reaching a useful η needs r = 2^a·u + 1 with u small. That is an exponential family, O(log n) candidates per n, hence O(n/log n) values — §3.3 and §4.3. **Its share arrives in bursts rather than declining**, since each usable r serves an interval of n proportional to r; the census row records why a monotone-decline test is the wrong instrument for it.

### 4.5 The asymptotic question is entirely Hardy–Littlewood

**Summary of the fates.**

| shape | fate | evidence |
|---|---|---|
| S1 | **(i)** thins | prime powers are O(N/log N); δ = 1 there, known exactly — §4.1 |
| S2 | **(i)** thins | needs a bounded cofactor n/Q(n) ≤ 1/δ₀, a density-zero set of n (the entangled construction takes any F, with no condition on ω(n)) — §4.1 |
| S3 | carries even n — **1/2** | §3.1; the counting check of §3.8 |
| S4 | **wins nowhere**: the cyclic-layer fused rung beats it at every c (§3.2.3), and at n ≡ 11 (mod 12) the two-part F = 4 shape beats the whole three-part family | §3.2 |
| **S7 at F = 2** | carries odd n — **five of the six odd classes**, n ≡ 1, 3, 5, 7, 9 (mod 12) | §3.2 |
| **S7 at F = 4** | carries odd n — **one odd class**, n ≡ 11 (mod 12) | §3.3.5 |
| S5 | **(ii)**: available at essentially every odd n, beaten almost everywhere. q = 2 pins η = 1/u, so clearing the ceiling needs r = 2^a·u + 1 with u small — effective at O(n/log n) values | §3.3, §4.3 |
| S6 | **(ii)**, with a plausibly *finite* winning set | available at essentially every even n and beaten at all of them; its ceiling is 1/9 on an exponential q = 3 family and 1/16 on the plentiful ones; **0 winners in range** — §4.2 |
| S7 at F ≥ 3 | **(iii)** at odd n, where c is forced to a power of 2; at even n, **co-carrier at n ≡ 2, 8 (mod 12)** (F = 3, safe-prime r: its ceiling 0.13397 ties S3's obstructed ceiling there exactly, §3.3) and **(ii)** at the other even classes, where it loses to S3's 1/4 | §3.3, §4.3, §4.4 |
| the escape routes | **(iii)**: effective at a vanishing but only logarithmically thinning proportion | all four routes measured — §4.3 |
| S8, S10 | cannot occur | excluded by D1 and D2q's twist collapse |
| S9 | **(ii)**, decisively: occurs, but capped at n^{3/2}/2 by D2, so δ = O(n^{−1/2}) | §4.4; `enumeration-proof.md` Part D2 |

The live shares sum to 1: **1/2 to S3** (the six even classes) and **5/12 to S7 at F = 2** (five of the six odd classes), leaving **1/12 to S7 at F = 4** at n ≡ 11 (mod 12). At n ≡ 2, 8 (mod 12) the 1/6 that S3 carries is shared with S7 at F = 3, which attains the same ceiling (§3.3); how the tie splits is a supply question. S4, S5, S7 at F ≥ 3 apart from those two cases, and the escape routes take no share of the limit. Note that for the first two this is a matter of being **beaten**, not of being absent: both are available at a positive density of n — S5 at essentially every odd n, S7 at F ≥ 3 at essentially every even one — and it is their ceilings that lose. Only the O(n/log n) subset where they clear their residue's ceiling shows up at all.

Since the multiplicative engine vanishes in density, the asymptotic behaviour of μ\*(n) for almost all n is set by the additive families, whose ceilings are the mod-12 table of §3.3 and whose availability is a Bateman–Horn question. In particular the ladder constants of §5 of the notes — the §3.3 constants — are the right asymptotic quantities, and the fused family's 1/2 and 1/3 are not, however dominant they look in the table.


### 4.6 The upper bound as one theorem: δ(n) ≤ C_i·n/(n − 1) off a set of O(N/log N)

*§§3.3–4.5 argue the ceilings shape by shape. This section puts them together into one statement, with the error term uniform over the class, because the ess lim sup row of `orbital-evasiveness-notes.md` §12 needs exactly that. It uses no supply hypothesis. Every input is one of the following: a result proved elsewhere and cited; a finite congruence check (`scripts/ceiling_upper_check.py`); or a counting argument written out here.*

> **Theorem 4.6.** For each residue i (mod 12) let C_i be the ceiling of §3.3.5. There is an explicit set E ⊂ ℕ with #(E ∩ [1, N]) = O(N/log N) such that every n ≡ i (mod 12) with n ∉ E satisfies
>
> **B(n) ≤ C_i·n²/2, i.e. δ(n) ≤ C_i·n/(n − 1).**
>
> Hence, given the enumeration theorem μ\* = B, **ess lim sup δ ≤ C_i on S_i**, with o(1) = C_i/(n − 1) independent of everything except n.

**Inputs.**

- **(I1) The optimum above 1/25 lies in the census list.** This is Proposition 1 of `ladder-completeness.md`, proved, with its fallback-freeness from `enumeration-proof.md` Theorem E.5. When B(n) > C(n,2)/25, some optimum is one of the following: S2; S3, S4, S5 or S7 with F ≤ 16 (one matching class of F blocks of a prime power c, beside one foreign prime r); S6; or S11. Every C_i is at least 7 − 4√3 > 1/25, so (I1) applies at every n we need to bound.
- **(I2) The two-foreign shapes are below every relevant ceiling.** Proposition 2 there, Lean-checked (`TwoForeign.s6_ceiling`, `s11_ceiling`), gives S6 ≤ C(n,2)/9 with n even, and S11 ≤ C(n,2)/16. Every even-class ceiling is at least (2 − √3)/2 > 1/9, and every ceiling is at least 7 − 4√3 > 1/16.
- **(I3) The foreign efficiency.** This is §3.3.2. Write r − 1 = 2^v·u with u odd, and let L be the largest prime power dividing u. The best top prime gives η(r) = max(1/u, L/(2^{v−1}u)), and the foreign term of the configuration is at most η(r)·r²/2.

**Step 1: a one-class shape is bounded by a cap, pointwise.** Take a configuration n = Fc + r and let s = Fc/n be the class share. Its value is a minimum over several terms. Keep only two of them: the intra term F·C(c,2) ≤ (s²/F)·n²/2 and the foreign term ≤ η(r)(1 − s)²·n²/2. Then

> value ≤ (n²/2)·max_s min(s²/F, η(1 − s)²) = cap_F(η(r))·n²/2,

because the two branches cross at s = √(Fη)/(1 + √(Fη)), where both equal η/(1 + √(Fη))². This holds at every configuration, not only near the balance point, and the only loss is the factor n²/(n(n − 1)). S4 (two unfused classes of c with r = n − 2c) gives cap_4(η) ≤ cap_2(η), by the same computation with intra c²/2 = (s/2)²·n²/2. S5 is F = 2 read with q = 2, so it falls under the 1/u branch of η(r). So every shape of (I1) except S6 and S11 is bounded by cap_F(η(r))·n²/2.

**Step 2: F ≥ 8 never reaches a ceiling.** cap_F(η) ≤ cap_F(1) = 1/(1 + √F)², and cap_8(1) = 0.068227 < 7 − 4√3 = 0.071797. Only F ≤ 7 remains, at either parity. (This extends §3.3.5's odd-n remark to even n.)

**Step 3: outside two small families, η(r) is limited by congruences on r.** Put η̄(r) = 2^{1−v}·(1/3 if 3 | r − 1, else 1). Then

> **η(r) ≤ max(η̄(r), 1/11)**, unless (a) u ≤ 9, or (b) u is a power of 3 and v ≤ 4.

*Proof.* If u ≥ 11 then 1/u ≤ 1/11. For the second branch there are four cases:
- u a prime power not divisible by 3: L = u, and the branch is 2^{1−v} = η̄.
- u a power of 3: the branch is 2^{1−v}, which is at most 1/16 once v ≥ 5. Otherwise this is case (b).
- 3 | u and u not a prime power: L ≤ u/3, so the branch is at most η̄.
- 3 ∤ u: then η̄ = 2^{1−v} ≥ the branch, since L ≤ u.

∎

The floor 1/11 is harmless, because cap_1(1/11) = 0.0537 < 7 − 4√3, so it cannot raise any cap above a ceiling. Since η̄ is decreasing in v, it is enough to know a lower bound for v. Reading r mod 16 gives v exactly for v ≤ 3 and v ≥ 4 otherwise.

**Step 4: the congruence table.** Assume both blocks are generic, meaning c is a prime power coprime to 6 (not a power of 2 or 3) and r falls under neither (a) nor (b). In any configuration above the ceiling both blocks are large: the foreign term forces r/n = 1 − s > √(C_i/η) ≥ √C_i > 0.26, so r > 3 and gcd(r, 6) = 1. Then r ≡ n − Fc (mod 48) with c ranging over the units mod 48, and η̄(r) is a function of r mod 48. `scripts/ceiling_upper_check.py` takes the maximum of cap_F(max(η̄, 1/11)) over every n mod 48 in the class, every F ≤ 7 and every unit c mod 48 with r coprime to 6. **At every one of the twelve classes the maximum equals C_i exactly**, and it is attained at the (F, η) of §3.3.5. So the congruence derivation of §3.3.4a is also an upper bound over all F ≤ 7 and both parities, not just a statement about the balanced shape.

**Step 5: the exceptional set.** E is the union of the following:

| piece | why it can exceed C_i | count up to N |
|---|---|---|
| prime powers (S1) | δ = 1 | O(N/log N) |
| n = F·c with c a prime power and F ≤ 13 (S2 beating a ceiling: δ < 1/F, so F < 1/C_i ≤ 14) | the multiplicative engine | ≤ 13·#{prime powers ≤ N} = O(N/log N) |
| n = Fc + r with F ≤ 7 and **c a power of 2 or of 3** | Step 4 assumed gcd(c, 6) = 1 | O(N/log N) |
| n = Fc + r with F ≤ 7 and **r − 1 = 2^v·u, u ≤ 9** (Fermat primes, S5's route) | Step 3 (a) | O(N/log N) |
| n = Fc + r with F ≤ 7 and **r − 1 = 2^v·3^e, v ≤ 4** (the "(r − 1)/2 a power of 3" route of §4.3, widened to v ≤ 4) | Step 3 (b) | O(N/log N) |
| n < 30 | edge cases of (I2) | O(1) |

These are §4.3's routes, with the bound on u and on v stated explicitly. Each of the three middle rows uses one counting lemma.

> **Counting lemma.** Let G ⊂ ℕ with #(G ∩ [X, 2X]) ≤ K for every X. Let α ∈ (0, 1), and let F range over a finite set. Then the number of n ≤ N of the form n = Fg + p or n = g + Fp, where g ∈ G, p is a prime power, and g ≥ αn, is O_{K,α,F}(N/log N).

*Proof.* For fixed g and F the other block lies in [0, g/α], an interval that starts at 0. So Chebyshev's bound on prime powers up to g/α is enough: there are O(g/log g) admissible values, and Brun–Titchmarsh is not needed. Then sum over g ≤ N in G:
- the g ≤ √N contribute O(√N·log N) in all;
- for g > √N, log g ≥ (log N)/2, so they contribute O(Σ_{g ≤ N} g/log N) = O(N/log N), because the sum of a geometric family's members up to N is O(N). ∎

(In Lean, `EscCount.fam_thin`. A family is given by an index function P with 2^k ≤ P(k) and 2·P(k) ≤ P(k + 1) + 1, and `fam_sum` bounds the sum of its members up to x by 2x + log₂x + 1.)

Each family has a bounded number of members per dyadic range:
- powers of 2 and of 3: one or two;
- 2^v·u + 1 with u ≤ 9: five;
- 2^v·3^e + 1 with v ≤ 4: four.

The share condition g ≥ αn holds as follows:
- for a pinned foreign block, α = 0.26, from Step 4;
- for a pinned matching block, s²/F > C_i forces c/n > √(C_i/F) ≥ √(0.0718/7) > 0.1.

**What is used, and its standing.**

| input | standing |
|---|---|
| μ\* = B (lower and upper halves) | `enumeration-proof.md`; Lean `PartEMu.e6_mu`, upper half under `HypHuppert` |
| (I1) Proposition 1, Theorem E.5 | proved (`ladder-completeness.md` §2; `Prop1Final.prop1`), one reading |
| (I2) Proposition 2 | Lean (`TwoForeign`) |
| (I3) η(r) | §3.3.2, and exact. In SAFE the foreign term is orb(r, t) = min(r·t/2 if t is even, else r·t; C(r,2)) (Lean `Basic.orb`), where t is the order of the top-prime twist, a q-power dividing r − 1. For q odd, t ≤ L is odd, so orb ≤ r·L = η-branch·C(r,2), with the η-branch equal to L/(2^{v−1}u). For q = 2, t ≤ 2^v, so orb ≤ r·2^{v−1} = C(r,2)/u. So orb(r, t) ≤ η(r)·C(r,2) holds exactly. |
| Steps 1–4 | Lean `EssUpper` (`cap_pointwise`, `capF_ge8`, `eta_le`, `table`); Step 4 is also `ceiling_upper_check.py`, and its logic is the hand derivation of §3.3.4a. `EssUpper.config_bound` applies Steps 1–4 to a single configuration. |
| assembly | Lean `EssUpperAssembly`: `mu_upper` (the theorem, under `HypHuppert`) and `ess_limsup_le`. Step 5 is `EscCount.esc_thin` and `hypEscThin`, so the ess lim sup row needs only `HypHuppert` (`EscCount.ess_limsup_le'`). Lean's `Esc` uses share 1/4 for both pinned blocks and F ≤ 7, which is coarser than the 0.26 and 0.1 of Step 5 but the same counting lemma covers it. |
| Step 5 | Chebyshev only (Mathlib's `Chebyshev.pi_le_log4_mul_div`, through `CoverDensity.esc_count`), so unconditional; Lean `EscCount` |

**What this does not say.** It is an upper bound only. That the ceilings are approached on a density-one set is the lower half, which needs (BCG-AA). The upper bound needs no supply hypothesis because an upper bound never has to exhibit a configuration. It also says nothing about lim sup, which E carries. The O(N/log N) is a rate for E, not a claim about how fast δ approaches C_i from below; that is `approach-rate-note.md`.

---

## 5. A single global lower bound

> **The constants of this section are contingent on a group-theoretic accident, and it is worth knowing which one.** Every ceiling here traces to a block being **2-homogeneous** — a single orbital of size C(c,2), so a block can carry full density, and the optimisation below is what one does *once that is given*. Solvable 2-homogeneous groups exist at every prime power, which is why the method has anything to optimise. **3-homogeneously they exist only at degrees 3, 4, 5, 8 and 32** — the last two regular on triples, all five Oliver — so at k = 3 the family is finite, the ceiling apparatus vanishes asymptotically, and the best available threshold is Θ(n²) against C(n,3); see `three-uniform-note.md` §3.1. The optimisation is not the heart of the method; it is the dividend of 2-homogeneity.
>
> **2-homogeneity, not 2-transitivity, is the right name for what is being spent here**, and the difference is exactly the arithmetic this section runs on. AGL(1, c) is 2-transitive and always suffices, but at **c ≡ 3 (mod 4)** the index-2 subgroup with twist (c−1)/2 is already 2-homogeneous, because omitting −1 fuses the two halves of each difference class — which is precisely the orb(c, d) = cd case of §3.2.3 (d odd, so −1 ∉ the twist and the single unordered orbital has size cd = C(c,2)) and the reason c ≡ 3 (mod 4) governs which rung is reachable throughout §3.3. Naming the property 2-transitivity would make the η bookkeeping look like an unrelated coincidence rather than the same fact counted twice.
>
> *One degree of freedom that is **not** hidden in these ceilings:* whether a block's twist is read in GL(1, c) or in the semilinear ΓL(1, c). At k = 2 that choice provably changes no orbital minimum (`enumeration-proof.md` J0a), so the ceilings here are insensitive to it. At k = 3 it does change the minimum, which is a further respect in which the k = 2 constants are contingent.

The residue analysis gives six distinct δ₀ across the residue classes mod 12 (§3.3). It is worth collapsing them into a single number that should hold everywhere, even at the cost of being loose.

> **Read δ against the right literature, because the obvious comparison is a category error.** The known unconditional lower bounds on the number of *queries* forced by a nontrivial monotone property run Rivest–Vuillemin n²/16 → Kleitman–Kwiatkowski n²/9 → Kahn–Saks–Sturtevant n²/4 → Korneffel–Triesch → **Scheidweiler–Triesch n²/3 − o(n²)**, the current best. Our floor of ≥ 1/25 is about 0.02n², a factor of roughly 16 below that — and the two numbers are **incomparable, not competing**.
>
> **δ measures *which properties* the method reaches; c(n) measures *how many queries* are forced for all of them.** Scheidweiler–Triesch bound D(P) from below for every nontrivial monotone property. What δ does is different in kind: m\* ≥ δ·C(n,2) gives **full evasiveness** — exactly C(n,2) queries, the maximum possible — for every property of dimension below m\*. A weak bound on all properties and an exact result on a restricted class do not sit on the same scale, and a small δ next to a larger n²/3 says nothing about the strength of either.

**Where the floor lives.** The worst residues are **n ≡ 11 (mod 12)**, with δ₀ = 7 − 4√3 = 0.07180 — the odd classes carrying the ℓ = 3 obstruction. The low values sit there: the global minimum n = 2759 and the runner-up 2183 are both ≡ 23 (mod 24), and all ten block minima of §5's table are ≡ 11 or 23 (mod 24). Finite-n record holders are low from *supply* failure rather than from a low ceiling, so class membership of the argmin is weaker evidence than the ceiling table itself.

> **The finite-range minimum is set by whichever engine happens to be weakest at the extreme value, and that alternates.** Over the contiguous range [6, 10⁶] the smallest density is

> **175813/3804661 = 0.046210 at n = 2759 = 31·89, witness `2x653 + 1x1453*`** — the exact table now covers the whole range the ladder scan once bounded, and contains the argmin rather than stopping short of it; the runner-up is 0.048039 at n = 2183 (`6x251 + 1x677*`), and nothing else below 10⁶ is under 0.05 —

a **fused class beside a foreign block** at **n ≡ 23 (mod 24)**. It is **foreign-bound**: the binding term is orb(1453, 121) = 175,813 at q = 11, against an intra term of 2·C(653,2) = 425,756 and larger cross terms; the runner-up 2183 is foreign-bound too, on orb(677, 169) = 114,413 at q = 13 against 6·C(251,2) = 188,250. **Which term binds is a property of the record-holder, not of the record**, so it changes silently whenever the argmin does — re-derive it from the witness rather than carrying it forward. *(The previous holder, v4's n = 1817, was intra-bound at a twist cut by an F_mid strip; that strip is not a condition, and 1817 now scores 0.091483 at the full twist.)* The runner-up mechanism is multiplicative granularity: n = 2303, a member of the δ ≤ 1/16 tail, sits at 0.059833 on `6x251 + 1x797*` — the same fused class as 2183 beside a different foreign prime — and among the pure fused classes the low rows are those whose smallest prime-power cofactor is large, where the engine delivers only 1/F and nothing additive competes. Which of the two owns the record at a given frontier is not stable, and **the record-holder's mechanism is a range-scoped claim that expires silently** — `check_doc_figures.py --pass scope` catches numeric range assertions but not claims about mechanisms, which is the failure mode `pending-checks.md` A5 records. Re-read this paragraph at every extension. Asymptotically neither mechanism is the story: the class-23 additive ceiling takes over, which is the §3.7 handover seen from the floor's side.

`ladder_verify.py` computes, for each n, the best density achievable by four explicit families, scanning the block size over a window wide enough to contain every balance point — now **x ∈ [0.10, 0.85]** and fusion counts 3..16 ∪ {25}; the earlier window [0.10, 0.55] clipped the winning c at 274 tabulated n, understating them by up to 1.8×, none of which touched the minimum (`pending-checks.md` R7a). Over all composite non-prime-power **n ≤ 10⁶** (78 minutes, at the old window; the rerun at the corrected one can only raise entries) the smallest value is

> **δ ≥ 175813/3804661 = 0.046209898…, attained exactly at n = 2759.** *(Quoted as a fraction deliberately: the 5-place rounding 0.04621 is **above** the true value, so it cannot stand after a ≥.)*
>
> The run to 10⁶ at the corrected scoring is complete: **44,091** worklist entries, minimum **0.04621 at n = 2759**, and no entry anywhere below 0.04. Both corrections moved it in the same direction — the entangled repair, and then the S7 branch keeping its full twist — and the second lifted the [10⁴, 10⁵) decade clear: its minimum is now 0.05829 at n = 22139, where the understating scan reported 0.04801 at n = 11183.
>
> **The ladder is sharp where it binds, and the two bounds pinch.** Running the enumerator at the argmin gives **B(2759) = 175813 / C(2759,2) = 0.0462099**, equal to the ladder's own value there. Since the ladder is a construction (a lower bound on μ\*) and B is the enumeration bound (an upper bound, granting μ\* ≤ B_safe), the two meet:
>
> > **μ\*(2759)/C(2759,2) = 175813/3804661** exactly — in lowest terms, since 3804661 = 7·31·89·197 and 175813 = 11²·1453 — and since every other n in range has a ladder value strictly above it, this is the **unique global minimiser**:
> >
> > **min { μ\*(n)/C(n,2) : n ≤ 10⁶, composite, not a prime power } = 175813/3804661 = 0.046209898…, attained only at n = 2759.**
>
> **State this as a fraction, or truncate — do not round.** The decimal is 0.04620989885…, so the natural 5-place rounding **0.04621 lies above the true value** and "δ ≥ 0.04621" is literally false at the one n that attains it. Every quotation of this floor as a lower bound must use the fraction, or a truncation such as **0.046209**, and the same applies to the surrounding text: where 0.04621 appears as a *label* for the minimum it is harmless, but where it appears after a ≥ it is wrong.
>
> *The same care is owed to the rest of the scan, and it survives it.* `ladder_verify.py` prints to five places, so any entry could sit up to 5·10⁻⁶ below what it shows. The lowest printed value among the other 44,090 entries is 0.04801 at n = 11183, hence at worst 0.048005 — still clear of 175813/3804661 by more than 0.0017, so neither the minimum nor its uniqueness depends on the printing precision. *(That runner-up was a scoring artefact and has risen: the current table gives n = 11183 at 0.065738. The runner-up is now n = 2183 at 0.048039.)*
>
> That is an *exact determination of the minimum*, not a bound on it, and it is why the adaptive run stopped after one value: with M pinned at 0.0462099 no other entry can fall below it, so nothing else needed computing.
>
> **What the minimiser looks like, and why it is the hard case.** The witness is `1x1453* + 2x653` at q = 11 — a fused pair of 653-blocks beside a foreign prime r = 1453 — and the binding class is the **foreign intra orbital r·Q = 1453 × 121 = 175813**, not the matching term (2·C(653,2) = 425756, more than twice as large). The foreign twist has order Q = 121 = 11², a prime power as Lemma B′ requires, and its cofactor is **(r − 1)/Q = 1452/121 = 12** — exactly (BCG)'s d ≤ 12, at the boundary. So the worst n in a million is worst because its foreign block is as inefficient as the hypothesis permits and no more.

This is a *lower* bound on δ(n), not δ(n) itself, since it uses only four families. No class is anomalously weak relative to its own cap: the per-class minima of δ/cap run from **0.471 to 0.693** on the exact table, the spread expected from representation availability alone. The one residue that did not rise when the fused rungs were added is **n ≡ 11 (mod 24)**, and the reason is instructive rather than anomalous.

> **The fused rungs double the intra term and nothing else, so they are invisible wherever the foreign block binds.** At every odd residue where a fused rung is reachable, the configuration realising the *class minimum* binds on its foreign term, not its intra term — checked directly at each. Fusing cannot move a value whose bottleneck is the foreign block, so what fusion changes at most of them is the value at some *other* n in the class, which then displaced the old minimum. At n ≡ 11 (mod 24) nothing displaced it.
>
> Worked at n = 11819 = 53·223, a class-11 value where the three-part family does poorly (it reaches 0.06814; the class minimum is n = 2759 at 0.046210 — n = 6275, the class minimum on the older scan at 0.04815, is now 0.079825): the best three-part split is c = 2069, r = 7681, and r − 1 = 7680 = 2⁹·3·5 has **odd part 15**, so η = 1/15 at q = 2 and at most 0.0013 at any odd q. The intra term is C(2069,2) = 2,139,346 and the foreign term is 1,966,336 — the foreign one binds, and doubling the intra to 4,278,692 changes nothing. Both fused readings return exactly the unfused value. (The cyclic rung keeps the full twist at every c (§3.2.3), so the residue of c is irrelevant here; the foreign term binds regardless.)
>
> **And residue 11 is the one most exposed to this**, by construction: it is the doubly-obstructed class, needing η = 1/6, the hardest efficiency in the table. A class whose ceiling already assumes a scarce foreign efficiency is the class whose weak values will be foreign-bound, and foreign-bound values are exactly the ones fusion cannot lift. So the residue that failed to move is the one the model predicts should fail to move.

**The floor rises with n**, as the singular-series picture requires — once representations near the balance point become plentiful, the achievable density approaches the class cap. Block minima over the blocks of 10⁵:

| block | block floor (exact table to 10⁵, ladder table beyond) | at n |
|---|---|---|
| [0, 10⁵) | **0.04621** | **2759** |
| [10⁵, 2·10⁵) | 0.06391 | 118703 |
| [2·10⁵, 3·10⁵) | 0.06543 | 213107 |
| [3·10⁵, 4·10⁵) | 0.06648 | 318239 |
| [4·10⁵, 5·10⁵) | 0.06654 | 474239 |
| [5·10⁵, 6·10⁵) | 0.06678 | 504107 |
| [6·10⁵, 7·10⁵) | 0.06673 | 615359 |
| [7·10⁵, 8·10⁵) | 0.06764 | 725567 |
| [8·10⁵, 9·10⁵) | 0.06767 | 801239 |
| [9·10⁵, 10⁶) | 0.06679 | 997559 |

The first block contains the global minimum; every block after it sits above 0.063 and the trend is upward (not monotone block to block), with the last six all above 0.066 against the asymptotic ceiling of 0.071797.

**Every one of the ten block minima falls in class 11 or 23** — eight at 23, two at 11 — which is the ceiling table landing where it should, those two classes sharing the lowest cap. That is read off the first column alone and owes nothing to the sampling.

> **These are real minima, and the early-exit trap is worth naming.** `ladder_verify.py` stops scanning once a value clears its `stop_at`, and returns *some* value above it rather than the family maximum — so any per-block figure sitting at the threshold is a truncation artefact rather than a minimum. Blocks reporting exactly 0.9 × cap, or exactly the asymptotic constant, are the signature, and it sits precisely where the signal is. The script labels a clamped block floor as such — no block in the table above is clamped, all sitting below the asymptotic bound — and reports the untruncated sampled minimum in the second pair of columns; that series is what shows the envelope climbing as the ω(n) = 2 population thins, which is §4's prediction. Note what the agreement between the two columns does *not* show: both run the same four families, so it tests the clamping and says nothing about whether a family is missing. The check for that is the per-residue min-ratio spread above. Sampling uniformly for that purpose does not work — the values attaining a minimum are rare and structured, and a uniform sample overstates by a factor of two or more.

So the low-density dips are a small-n phenomenon and the asymptotic floor is the ceiling at **n ≡ 11 (mod 12)**.

> **Why the extremal residue is mod 12, as is everything else.** The local obstructions at ℓ = 2 and ℓ = 3 see only n mod 12, and nothing in the ceiling table sees anything finer (§3.3.4): at F = 2 the 2-adic dependence is mod 4, and the genuine mod-8 condition at F = 4 is constant on its class. So the extremal class is keyed no more coarsely than the rest of the table. The minimum over all residues is **7 − 4√3 = 0.071797**, attained on **n ≡ 11 (mod 12)**.

<!-- DUP:density_floor_conjecture -->
> **Conjecture (global density floor).** For every composite non-prime-power n, **μ\*(n) ≥ C(n,2)/25**, i.e. δ(n) ≥ 0.04 — verified unconditionally over the four-family ladder's range (corrected scoring, complete: **δ ≥ 175813/3804661 = 0.046209898…**, attained at n = 2759, over n ≤ 10⁶); and asymptotically **δ(n) ≥ 7 − 4√3 − o(1) = 0.071797…**, the extremal residue being **n ≡ 11 (mod 12)**, the odd class carrying the ℓ = 3 obstruction.
<!-- /DUP -->

> **The finite constant was 1/50 and the gap between the two forms is the interesting part.** 1/50 was set when the observed floor was near 0.026 and falling with every extension of the range, so it was a modest safety margin under a moving target. The target then stopped moving down and moved up, and every fall turned out to be a scoring deficiency rather than a property of μ\*: the pre-repair shape space read n = 2291 at 0.037524 where the true value is 0.068522, and the pre-repair ladder read n = 8927 at 0.02516 where the corrected families reach 0.0554 — still on the worklist, but at more than double the old score. **The drift is one-directional for a structural reason.** B(n) is a *maximum* over admissible configurations, so a missing shape can only depress it — and a missing shape has no witness, hence nothing in the pipeline can detect one, whereas an over-credit is caught by re-deriving μ\* from the recorded witness. The errors that survive to be found later are therefore biased toward those that lower the floor, which is why the ratchet has run upward and why 1/25 should also be read as likely loose.



*Reading the conjecture.* The asymptotic constant is cap_F(η) = η/(1 + √(Fη))² at η = 1/3, F = 4 — the joint optimum at the odd residues carrying the ℓ = 3 obstruction. Both halves of n ≡ 11 (mod 12) reach it, since the F = 4 shape is indifferent to the mod-8 split that separates 11 from 23 (§3.3). The asymptotic half says the *worst* n eventually reach what the balanced family guarantees; it is a floor, and individual n exceed it freely.

**The asymptotic half is exactly what (BCG) buys — and which variant is granted decides the quantifier it comes back with.** Granting (BCG-AA) instead yields the same bound for **almost all** n, which is materially cheaper: (BCG-AA) follows from a fixed Bateman–Horn system (§3.5.3), whereas (BCG-AL) does not follow from any, so the almost-all form of the asymptotic half is a theorem modulo a prime-tuple conjecture while the every-large-n form is of Goldbach difficulty. Granting Hypothesis (BCG-AL) of §3.5, every sufficiently large n admits a representation at its own class ceiling, so δ(n) ≥ δ₀(n) − o(1) ≥ 7 − 4√3 − o(1) with the minimum at n ≡ 11 and n ≡ 23 (mod 24). The finite half — δ ≥ 1/25 at *every* composite non-prime-power n — is not implied by either variant of (BCG), both being eventual statements; it is verified to 10⁶ by the ladder and supported by the margin below.

The constant 1/25 is deliberately loose, though less so than 1/50 was. Two things are absorbed into the margin: the finite exceptional set of §3.5, whose members fall back on whatever configuration they can find, and the windowing loss of §3.4, which costs Θ(ε) (the maximum is a kink, §3.4's gotcha) when the balance point is not exactly available. The measured margin is 15.5% — the ladder's floor is 175813/3804661 = 0.046209… against 1/25 = 0.04 — so 1/25 is close to what the current families actually deliver, and a sharper constant would want either B computed at the next several worklist entries or a fifth family.

### 5.1 The branch-and-bound, and what it currently establishes

The worklist admits a search that converges fast, because `ladder_verify` returns a *lower* bound: if LB(n) ≥ M for the standing minimum M, then δ(n) ≥ M and n cannot lower it, so n is discarded without computation. Take the smallest known δ as M, discard every candidate with LB ≥ M, compute δ at a survivor, lower M if it beats it, repeat.

> **The ladder is tight wherever both are known, and what makes that true is the S7 branch keeping its full twist.** Joining the worklist against the computed table — `validate_table_v3.py --ladder`, which reads both files and recomputes nothing — the ladder never exceeds B(n), which is the correctness half and the one the floor rests on, and it **equals** B(n) at every one of the **28** values in both at the time of that join; the ladder table now agrees with the exact table at all 90,299 values to 10⁵ (`validate_table_v3.py --baseline`). So on the measured range the four families do not merely bound δ(n), they attain it, and the ladder's advantage is entirely in cost: O(n/log n) per value against the enumeration's n^2.9. That is the empirical basis for reading the floor out to 10⁶ as an estimate of δ rather than only as a bound.
>
> **The gotcha, and it is the one that decides whether the previous paragraph is true.** A fused class's twist must **not** be cut by the block count. The tempting argument — the rotation C_F_mid and the twist's cyclic part share one cyclic layer, which has a unique subgroup of each order — treats a *quotient* of the layer as a subgroup of it; an entangled generator supplies rotation and full twist together at any F_mid (§3.2.3). Cutting the twist anyway is safe in the ladder's own direction, since understating a family lowers a max over families and leaves every floor a valid lower bound — but it is not free, and it does not fail loudly. It bites hardest at even F with c ≡ 1 (mod 4), where the strip removes the 2 from c − 1 and halves the intra term, which is exactly the fused-plus-foreign shape that wins at the arithmetically weakest n. Under the cut the ladder fell short of B at 16 of the 37 values then joined, by up to 1.81×, and every shortfall was of that shape; with the full twist it is tight at all 28 that survive into the corrected worklist — the count falls because entries that were only in the worklist by virtue of being understated are no longer in it. **A ladder that understates is still a valid floor, so nothing in §5's minimum depended on this — what depended on it was every statement about the *shape* of the low tail**, since an understated value is indistinguishable from a genuinely weak one in a worklist. *The rerun bears that out precisely: the floor and its argmin are unchanged, both having been tight against B already, while the worklist shed 1,299 entries and two of the four decade minima rose.*
>
> The check also runs in the other direction: a ladder value *above* B(n) would mean a family scored too generously, a shape missing from the enumeration, or a broken collapse.
>
> **This became true only after the S7 family was given its layer split**, and the gotcha is worth keeping. A fused class of F blocks does not put every prime of F into the cyclic layer: F = F_mid·F_top with F_top a power of the top prime q (`enumeration-proof.md` G.2), so the foreign twist must avoid the primes of **F_mid**, not of F. Excluding all of F is a valid lower bound but discards every configuration whose foreign twist needs a prime dividing F — in practice **q = 2 with F even**, the Fermat-prime branch. It cost exactly one value in range: the ladder read **n = 935** at 0.04898 against B(935) = 0.07534, on `6x113 + 1x257*` with F_top = 2, F_mid = 3, binding on orb(257, 256) = 32,896. The repair lifts 935 above the asymptotic ceiling and 1007 from 0.06444 to 0.06494, changes nothing else below 5·10⁴, and leaves the global floor where the full corrected run puts it, 0.046210 at n = 2759.

**The ladder alone now settles the range**, without the branch-and-bound needing to compute a single B(n) — and above 1/25 its value is not merely a floor but, up to one named exception, the value itself: `ladder-completeness.md` shows the menu contains a B-optimal configuration at every such n except where a two-foreign shape at a common top prime wins, which caps at 1/9 (even n) or 1/16 (odd n), loses to every class ceiling under (BCG-AL) at ε ≤ 0.129, and never wins on the table. The ladder equals B at all 90,299 exactly-computed values (to 10⁵), and `mu_ladder_exact.py` — the same menu scored exactly plus the two-foreign shapes, certified by Theorem E.5 — equals `mu_exact.py` at every one of them and extends the contiguous table to 10⁶ (921,265 rows, 0 uncertified). **And above 1/25 B is μ\*** (Corollary E.6), so at every n ≤ 10⁶ the ladder's value is a lower bound on μ\*(n) that is *attained* wherever it has been checked. Every one of the 44,091 worklist entries scores at least 0.04621, so M never falls below that and no survivor exists to examine. *Run against the 1/25 floor, the adaptive search returns an **empty** below-floor list — nothing in the range requires a μ\*(n) computation at all.* What the search is for is *sharpening* — computing B at the lowest entries to raise the verified floor — rather than establishing it. An illustrative run against an earlier, weaker ladder shows the shape of the descent:

> M → 0.041812 (n = 575) → 0.041107 (n = 2183) → 0.037524 (n = 2291) → 0.029282 (n = 3059) → 0.026117 (n = 3239), each step an n whose family score fell below the standing minimum. Under the corrected families none of those five is a candidate at all: 2291 reaches 0.068522, 3059 reaches 0.083906 and 3239 reaches 0.055155 (all exact B, in the table), and the descent terminates immediately.
>
> The order of examination changes which values get *recorded* — one can set the running floor and then be superseded by a smaller n examined later — but not the result, since the floor only falls and pruning is sound at every stage.

**What survives the enumeration defect, and what does not.** Every step used the table from below: `ladder_verify.py` scores explicit constructions, and B(n) ≤ μ\*(n) at every n where B(n) > C(n,2)/25 by Theorem E.5 — which is every n ≤ 10⁶, since the ladder's floor is 0.04621. So

> **min { μ\*(n)/C(n,2) : n ≤ 10⁶ composite, not a prime power } = 175813/3804661 = 0.046209898…, uniquely at n = 2759**

is proved, the ladder alone supplying every value's lower bound: every one of the 10⁶ values scores at least that, with the minimum at **n = 2759 = 31·89**, the runner-up being **0.04804 at n = 2183** and no third entry below 0.05. In particular **δ(n) ≥ 1/25 throughout**, with 15.5% to spare. And at the argmin the bound *is* a value: **B(2759) = 175,813** is in the table, equal to the ladder's own score there, so the minimum is determined exactly rather than bounded — which is what §5's box above states and what makes n = 2759 the unique global minimiser rather than merely the lowest entry.

**What the branch-and-bound has left to do: nothing.** The worklist holds **44,091** entries — every n whose family score falls below the asymptotic ceiling 7 − 4√3 — but **none below 1/25**, so it has nothing to eliminate against the conjecture as stated, and the adaptive run against a floor of 0.04 returns an **empty** below-floor list without computing a single B(n). Its sharpening role is also discharged: B = μ\* is known exactly at *every* n ≤ 10⁶, the low tail is **two** entries below 0.05 — 2759 and 2183, then 0.05051 at n = 2639 and 0.05516 at n = 3239 — all inside that range with B equal to the ladder's score, and Corollary E.6 makes the ladder's value a lower bound on μ\* at every n ≤ 10⁶ regardless. So the verified floor to 10⁶ is 175813/3804661, exactly, with no exact-B computation left that could move it.

> **Probe before committing to any of them.** Finding one configuration that clears a threshold is sub-second; proving optimality is what costs hours. A targeted scan over the two-part census shapes, scored with `mu_enumerate_v3.py`'s own `value()`, reproduced B(n) exactly at all eleven worklist values where B was independently known.

`mu_enumerate_v3.py --floor M --adaptive` runs the loop as one job: it seeds at M·C(n,2) so any configuration above the floor rejects n immediately, prunes candidates whose lower bound has risen above the current floor, computes B(n) exactly only for survivors, and adopts a lower value as the new floor — which in turn tightens Proposition F.1's part-count cap ⌊1/√M⌋ for everything after it.

### 5.2 The hard range is bounded on both sides, and it is small

The worry motivating §3.5 — that between the computable range and the asymptotic one lies a middle where neither argument reaches — is answerable empirically, and the answer is favourable. Minimum of δ(n) over each decade, exactly (the table above, repeated here for the argument; the ladder's worklist bound agrees at every row of it):

| n | rows | minimum δ | attained at |
|---|---|---|---|
| [10², 10³) | 742 | 0.057034 | 527 |
| **[10³, 10⁴)** | 7,913 | **0.046210** | **2759** |
| [10⁴, 10⁵) | 81,580 | 0.058290 | 22139 |
| [10⁵, 10⁶] | 830,967 | 0.063906 | 118703 |

**The binding value is 0.04621 at n = 2759, in the [10³, 10⁴) decade, and the descent is now visibly one decade wide.** Every other decade clears **0.057**, and the minima rise monotonically on either side of the binding one — 0.05703 below it, 0.05829 and 0.06391 above. So the middle range where neither the computation nor the asymptotics reaches is a single decade, its worst value clears 1/25 by 15.5%, and that value is not merely a bound but an exact B — and, with the exact table now contiguous to 10⁶ and Corollary E.6 in hand, every decade is *computed* rather than bounded: there is no middle range left below 10⁶ at all, and the decade minima are exact values. *(The two upper decade minima moved substantially on the corrected scoring — [10⁴, 10⁵) from 0.04801 to 0.05829 — which is what turned "one decade wide" from a reading of understated values into a statement about δ.)*

## 6. Running the implication in both directions

Corollary 3.2 of the notes is an equivalence, so a lower bound on μ\* yields an additive prime statement — and, read the other way, an arithmetic hypothesis yields a bound on μ\*. §§6.1–6.8 run it **backwards**, from a floor to what it forces; §6.9 reports the **forward** direction, where a fixed prime-tuple hypothesis delivers the floor. The two meet: §6.7 shows a floor *demands* a shifted prime with a large prime-power divisor at bounded cofactor, and §6.9 shows that hypothesis *delivers* the floor, so the equivalence is not merely formal. It is worth being exact about *which* statement, because the natural reading is too strong.

**It does not force any single Bateman–Horn system to be solvable for all large n.** A bound μ\*(n) ≥ δ₀·C(n,2) says only that *some* admissible configuration reaches δ₀ — and which one may vary with n. Nothing in the framework privileges a particular system, and indeed the computed table shows the winning shape changing constantly with n.

**What it does force is a covering statement over a finite set of systems.** At density δ₀ the search bounds are all effective, so the possible **shapes** form a finite set depending on δ₀ alone. Getting that set right matters, since the covering statement is only as strong as the set is small — and §§6.1–6.5 are the work of getting it right.

**And it forces an arithmetic statement, which is a different kind of consequence.** The covering statement says *which systems*; the arithmetic one says what any of them must supply — a shifted prime with a large prime-power divisor, at bounded cofactor. That is the converse of the whole framework, so it is set out at the end of the section, in §6.7, where it can be read against §6.6's covering form.

#### 6.1 The feasibility criterion, derived

Write x_i = s_i/n for each part's share of n, so Σx_i = 1. Each part imposes one constraint, and they are all the same constraint:

- a **matching class** of F blocks of size c = x n / F has intra term F·C(c,2), of density **x²/F**;
- its **within-class cross** term is F·c² for odd F and (F/2)·c² for even F, of density 2x²/F and x²/F respectively — so it is never tighter than the intra term, and at even F exactly ties it;
- a **foreign block** has intra term at most C(r,2), of density **x²**, which is the F = 1 case;
- **cross terms** x_i x_j are implied once every x_i ≥ √δ₀.

So every part obeys x_i ≥ √(δ₀ F_i), with F = 1 for foreign parts, and summing:

> **Feasibility.  Σ_i √F_i ≤ 1/√δ₀.**

One criterion replaces the three that might be imposed separately, and it is strictly sharper than their conjunction. It gives k ≤ 1/√δ₀ (Proposition F.1) by taking every F_i = 1, and it gives **F ≤ 1/δ₀** — note this is *not* 1/√δ₀, which is the natural-looking but wrong bound: at δ₀ = 1/9 a single class of **nine** fused blocks is feasible. The tightest instance in range is `2x499979` at n = 999,958, where √2 = 1.4142136 against 1/√δ = 1.4142142, a slack of **0.0000006** — the Theorem 2.1 family n = 2·(prime) sits *on* the boundary and approaches it as n grows (at n = 2594, `2x1297`, the slack was 0.0003); the fused single classes at large F are the next tightest; `19x61` is admissible at n = 1159 with slack 0.034, though that n is won by `4x173 + 1x467*` at 0.088683. (The floor value — 0.046210 at n = 2759 — is lower but its winner's fused class is small, so it is not the binding test — the criterion binds where F is large *relative to* δ, not where δ is least.) **Checked against every winner over [6, 10⁶]: 0 of 921,265 violate it.**

Writing **L = 1/√δ₀** and **N(δ₀)** for the number of shapes the criterion admits:

| δ₀ | L | k ≤ | F ≤ | N(δ₀) |
|---|---|---|---|---|
| 1/9 | 3.000 | 3 | 9 | **24** |
| 1/16 | 4.000 | 4 | 16 | **65** |
| 0.051813 (`19x61`, an admissible fused class at n = 1159) | 4.393 | 4 | 19 | **83** |
| 0.04621 (the ladder floor to 10⁶) | 4.652 | 4 | 21 | **112** |
| 0.04 = 1/25 (conjectured) | 5.000 | 5 | 25 | **164** |

> *The floor row is keyed to the exactly-computed floor*, which is now the ladder's own global minimum to 10⁶ (175813/3804661 at n = 2759, inside the contiguous range) and so cannot move on extension below 10⁶ — only a scoring correction at n = 2759 itself would move it. The apparatus is in `shape-counting.md` §3.

**This column is the raw count and nothing has been removed from it yet.** §6.2 asks whether a shape names one system at all, §6.3 gives the reductions, and §6.4 counts what survives them — which is a far smaller and much more slowly growing set than the table suggests.

#### 6.2 Does a shape determine a single system? The one-size presupposition

*The whole count rests on each shape naming one Bateman–Horn system, so this comes first.* Naively each matching class carries its own free size, so the number of free variables would grow with the class count and a "shape" would not name a single Bateman–Horn system. What collapses them is the cyclic layer, and the argument is a density argument rather than a structural one — it is worth setting out carefully, because the crisp version of it is false.

**The twist orders are what the cyclic layer constrains, not the multiplicative groups.** A matching class of blocks of size c carrying a twist of order d has intra term ≈ c·d/2, so its density is c·d/n², and reaching δ₀ needs

> **d ≥ δ₀·n²/c**,  equivalently a twist fraction **d/(c−1) ≥ δ₀/x²** with x = c/n.

So a block needs a *bounded fraction* of its multiplicative group, not all of it: at x = 0.3 and δ₀ = 0.05 the fraction may be as low as about 0.55. Cyclicity of Γ₁/Γ₂ does not require the full C_{c_i−1} to embed, and it does **not** require the twist orders {d_i} of distinct classes to be coprime to one another: one diagonal generator carries them all (below). What the construction asks is that the twists avoid the foreign translation orders {r_b} (Lemma C).

**Two classes of equal size cost nothing**, because they can share a single *diagonal* twist: one C_d acting on both, contributing one factor rather than two. That is Theorem 2.1's construction and it is why S4 exists at all.

> **Linkage between parts is normal here, and is not what distinguishes one family from another.** §3.3's system is three conditions in a single variable, because c is determined by r and n; Lemma C's twist–foreign coupling and the distinct-foreign-prime rule are inter-part constraints as well. So a shape is not a set of independent size variables, and a family that adds a divisibility relation between two parts is not thereby a new kind of object. What separates families is the **degree of the system in its natural variable** — see §3.5.6, where the fallback families split into linear, higher-degree and exponential according to the exponent in the foreign twist.

**Two classes of unequal size are admissible, at every p — and the reason they do not appear is economic, not structural.** It is tempting to argue that independent twists d, d′ must be coprime, so at most one may be even and the other loses a factor 2, and that at odd p this is fatal. **That argument does not apply.** Part E's construction carries every p-characteristic twist on **one diagonal generator of the cyclic layer**, whose image in each class is that class's full twist; distinct p-characteristic classes therefore need no coprimality between their twist orders at all. What the cyclic layer requires is that the twists be coprime to the foreign translation orders {r_b} (Lemma C). The block rotations need no coprimality either: an entangled generator of order F_mid·d carries a rotation and the full twist together (§3.2.3). So there is no p = 2 versus odd-p asymmetry here, and the n = 551 configuration below is admissible for a more general reason than the coprimality of 255 and 127.

**What bounds the shape is a density ceiling — for the unfused case.** Take the unfused two-class case c = p^a > c′ = p^b, so c′ ≤ c/p and c + c′ ≤ n, whence c′ ≤ n/(p+1). The configuration's minimum is at most the smaller class's intra term, ≤ C(c′,2), so

> **δ ≤ (c′/n)² ≤ 1/(p+1)²** — 1/9 at p = 2, **1/16 at p = 3**, 1/36 at p ≥ 5.

So an *unfused* unequal-size shape is infeasible above density 1/9 whatever p is, and above 1/16 unless p = 2. Among unfused shapes **p = 2 and p = 3** can both reach the computed floor — p = 2 up to 1/9, p = 3 inside the δ ≤ 1/16 tail — and p ≥ 5 cannot. What keeps those two out is supply, not the ceiling: at p = 2 or 3 both block sizes are powers of a fixed small prime, the §4.3 escapes.

> **The bound is about the unfused reading, and fusing the smaller class breaks it at p = 2.** The derivation prices the smaller class at C(c′,2); a *fused* class of F′ blocks of size c′ is worth F′·C(c′,2), which is exactly the factor the ceiling does not carry. At p = 2 that is enough to clear 1/9: **n = 640 = 1·256 + 3·128** scores min(C(256,2), 3·C(128,2), 3·128², 256·384) = 24,384, **δ = 0.1192**. So "no unequal shape is feasible above 1/9" holds for the unfused reading only, and the one-size counts of §6.1 and §6.4 are exact above 1/9 only once fused unequal shapes are accounted for. **Gotcha: a ceiling derived for one reading of a shape does not transfer to its fused reading, and fusion is precisely the axis that multiplies an intra term.**
>
> *What that costs, which is little.* At odd p the same computation stays below roughly 1/(8p), so only p = 2 escapes; and a fused unequal p = 2 shape needs n to be a sum of two distinct 2-power multiples, which is a density-zero condition of the same kind as §6.5's other escapes. So these join the escape list rather than the covering accounting — but they must join it explicitly, since the ceiling argument above does not exclude them.

**Measured.** Scoring every unequal odd-p configuration at full diagonal twist: **none wins** — confirmed directly against the current table, where **0 of 921,265 winners over [6, 10⁶] have matching classes of two different block sizes, at any p** (S12 in the census; dominated above 1/25 by the merged fused class, `ladder-completeness.md` Proposition 1). (How close they come is measured in `shape-counting.md` §5.) Together with the earlier observation that no winner in the table has two matching classes of different sizes, that is the empirical side; the ceiling above is the structural side, and it says why.

**So the one-size presupposition is false but harmless.** Unequal-size shapes exist; they are escapes rather than competitors, exactly like the fusion shapes and the c = 2^a family of §6.5, and they sit outside the ceiling accounting for the same reason — the *unfused* ones at p ≥ 5 by the density ceiling above, and those at p = 2, 3 and the *fused* p = 2 ones by their density-zero supply. Two consequences for the counts below: at **δ₀ > 1/9 the one-size counts are exact up to that escape set**; below 1/9 the covering set gains a partition factor, tabulated in the box that follows. The n = 551 = 256 + 167\* + 128 configuration — two matching classes at 2⁸ and 2⁷, cyclic layer C₂₅₅ × C₁₂₇ × C₁₆₇ — is §6.5's second escape and the worked instance.

**The standing check.** Three readings could put an unequal shape inside the competitive range: **p = 3 unfused**, which the ceiling admits only inside the δ ≤ 1/16 tail, **p = 2 unfused**, which it admits up to 1/9, and **p = 2 fused**, which clears 1/9; all three are supply-limited (powers of 2 or 3), and above 1/25 all are dominated by the merged class (`ladder-completeness.md` Proposition 1). So whenever the low-density tail is recounted, check it against both. That is the whole residue of what this section leaves open.

> **What the partition factor costs below 1/9, in one line.** A shape records not only its parts but which matching parts share a size, so below 1/9 the covering set gains a **partition factor**, modest at the operative densities — 24 → 24 and 65 → 67 on the all-shapes counts, 15 → 24 for the additive disjunction at the conjectured floor. Three things survive it unchanged, and they are what matter here: **finiteness** (the number of distinct sizes is bounded by k ≤ 1/√δ₀, so every shape is still one Bateman–Horn system, in several size variables rather than one); **the ceiling table of §3.3** (an unequal shape's smaller class is capped at (c′/n)² ≤ 1/(p+1)², *below* the equal-size shape of the same part count, so such shapes enlarge the covering set without raising any class ceiling); and **the parity reduction** (every matching size is a power of the same odd p, hence odd). The growth becomes exp(c·δ₀^{−1/4}), worse than quadratic but far below the raw count's exp(2.53·δ₀^{−1/3}).
>
> So the exposure is to the specific numbers of §6.1 and §6.4 below 1/9, not to the structure of the argument. The full table, the penalty's derivation, and the boundary analysis that fixes its top row are in `shape-counting.md` §4.

#### 6.3 How the naive count overstates the covering set

Granting §6.2's presupposition, three reductions apply to the raw table, and they are worth keeping apart because only some are unconditional.

**(a) A shape is already a number-theoretic object, not a group-theoretic one — so census shapes and systems are different counts.** The Bateman–Horn system attached to a shape sees the part sizes and nothing else. It does not see *which layer* holds a fusion. So **S5 and S7 at F = 2 are one shape and one system** — both are n = 2c + r\*, realised by two different Oliver groups distinguished only by whether the block swap sits in the top or the cyclic layer (§3.2). The same holds for every fused shape. The consequence is that the census counts (S1…S12, twelve shapes) and N(δ₀) are measuring different things and must never be compared: one group realisation may serve several shapes, and one shape may carry several realisations. *This reduction is already built into N(δ₀) above*, which counts systems; it is listed because the comparison is the tempting error, not because it removes anything further.

**(b) Parity halves the set pointwise.** With p odd, c is odd, and every foreign r is odd, so n ≡ ΣF_a + i (mod 2), where i is the number of foreign parts. **A shape is available only at n of one parity**, so the disjunction at any given n runs over about half of N(δ₀). This one *does* cut the table: 24 splits 14 / 10 at δ₀ = 1/9, and at the old 1/50 floor the raw 982 split 498 / 484. (The c = 2^a escape sits outside it, as the remark above notes.)

**(c) Local obstructions prune further, per residue class.** §3.3 does this for the three-part family: at n ≡ 2 (mod 3) the full-efficiency system has ω(3) = 3 and vanishes identically, and the ℓ = 2 conditions cut the odd classes similarly. Every shape has such an analysis, and each removes that shape from the covering set at particular residues. **This is the one reduction not computed here.** Doing it for all shapes at the operative δ₀ is mechanical — each system is a few linear forms in one variable, and only ℓ = 2 and ℓ = 3 can obstruct (§3.3.1) — and it is the obvious next step, being the reduction most likely to be large: the three-part family alone loses a third of residues mod 12.

**What is *not* available is a domination argument.** One might hope some shapes are unconditionally beaten by others and could be dropped. The unconditional facts of that kind are already applied in generating the list: Lemma D1 removes F a power of p (bottom-layer fusion is absorbed into a larger block), Lemma D2 removes fused foreign blocks by domination rather than by exclusion, Lemma B′ removes foreign prime powers, and Part A removes fixed points. Beyond those there is nothing to drop at the level of systems: S4 and S7-at-F=2 realise the same system, and although S7-at-F=2 dominates S4 term by term (2·C(c,2) against C(c,2) on the matching term, every other term equal or larger), that compares two group realisations of one system and removes no system. So the list cannot be shortened by comparing shapes to each other.

#### 6.4 Counting the shapes, before and after the reductions

**The raw count is a weighted partition problem**, N(δ₀) summing m₁(M) + 1 over multisets M with Σ√F ≤ L. It grows like **exp(2.53·δ₀^{−1/3})** — subexponential in 1/δ₀, so halving the floor does not square the disjunction — by Meinardus' theorem applied to parts {√F}, whose Dirichlet series is ζ(s/2). Convergence is slow and the asymptotic overstates the exact count by about 11× at the densities of interest, so **use the exact sums in range and the asymptotic only for the growth**. Derivation, fit and the exact counts: `shape-counting.md` §§1–2.

**Applying the reductions changes the constant, and one theorem changes the count.** Reduction (a) is already in N. Reduction (b) halves it. What drops from the covering set for a **density** reason is exactly one family: the shapes with **no foreign part** — the single fused class S2 and its multi-class relatives, which need n itself to carry a prime-power divisor at a bounded cofactor (§6.5). Every shape *with* a foreign part stays: n = F·c + r puts the prime-power divisor on n − r, not on n, and such shapes are available at a positive-density set of n for every F. So the covering set is **N_foreign(δ₀) = N(δ₀) − #{multisets}** — every feasible shape with at least one foreign part — and parity is exact on it: with every block size odd, n ≡ Σ_a F_a + i ≡ Σ_{all parts} F (mod 2), so **a shape serves exactly the n of the parity of its total fusion count**.

> **The earlier form of this subsection dropped every fused shape from the asymptotic covering set**, on the reasoning that fusion shapes "cover a density-zero set of n". That is true of S2 and false of S7: n = 2c + r\* needs c a prime power, not n. The purely additive count it quoted — 15 systems at 1/25, 9 odd / 6 even — excluded the very shapes §3 shows set the odd ceilings, and §6.6's own collapse onto n = 4c + r named a shape the count did not contain. The table made the inconsistency visible: fused-plus-foreign shapes win 45.9% of [6, 10⁶], a share that has *grown* from 27% at the 2,600 frontier and 42.7% at 159,027. The corrected counts are below; the *structure* of the argument — finitely many explicit systems, computable from δ₀ alone — is untouched.

| δ₀ | L | raw N(δ₀) | **with a foreign part** | at odd n | at even n | *purely additive (old count)* |
|---|---|---|---|---|---|---|
| 1/9 | 3.000 | 24 | **9** | 6 | 3 | 6 |
| 1/16 | 4.000 | 65 | **25** | 11 | 14 | 10 |
| 0.046210 (verified to 10⁶) | 4.652 | 112 | **42** | 22 | 20 | 10 |
| 0.04 = 1/25 (conjectured) | 5.000 | 164 | **66** | **37** | **29** | 15 |

**And then Proposition 1 of `ladder-completeness.md` cuts this to a fixed short list, unconditionally, wherever δ₀ ≥ 1/25.** Above C(n,2)/25 the B-optimal configuration is in the ladder's menu — S2, S3, or S7 at F ≤ 16 (S4/S5 being the same systems as S7 at F = 2) — or is S6 or S11, two foreign primes at a common top prime with or without one matching class; nothing else. If μ\*(n) ≥ δ₀·C(n,2) then the optimum reaches δ₀, so the covering disjunction may be taken over those shapes alone. Dropping S2 (no foreign part) and applying parity — c and every r odd, so n = Fc + r is odd iff F is even, n = Fc + r₁ + r₂ is odd iff F is odd, r₁ + r₂ is even — the covering set at δ₀ = 1/25 is

> **odd n: n = Fc + r for F ∈ {2, 4, …, 14} (7 systems) and n = Fc + r₁ + r₂ for F ∈ {1, 3, 5, 7, 9} (5 systems) — 12 in all;**
> **even n: n = Fc + r for F ∈ {1, 3, …, 15} (8), n = r₁ + r₂ (1), and n = Fc + r₁ + r₂ for F ∈ {2, 4, 6, 8} (4) — 13 in all,**

with the F-bounds set by the feasibility criterion (√F + 1 ≤ 5 gives F ≤ 16; √F + 2 ≤ 5 gives F ≤ 9), and Proposition 1's own bound cap_F(1) ≥ 1/25 ⟺ F ≤ 16 (equality at F = 16) agreeing with the first. **Both are one loose at the boundary:** cap_16(1) = 1/25 exactly, and the exact count in `lean/Prop1.lean` (`fusion_cap`, at the closed line) gives **F ≤ 15**, so F = 16 is vacuous and the odd-n list has 12 systems, not 13. *(S11's F = 9 sits on the same kind of boundary, √9 + 2 = 5, and has not been checked the same way; if it is vacuous too the odd-n list is 11.)* The two-foreign systems cap at 1/9 (S6, even n only) and 1/16 (S11), and the F·c + r systems are capped too, by cap_F(1) = 1/(1 + √F)²: a floor strictly above 1/16 admits only F ≤ 8, and a floor at or above 1/9 only F ≤ 3. So strictly between 1/16 and 1/9 the odd-n set is **four** systems (F = 2, 4, 6, 8) and the even-n set **five** (F = 1, 3, 5, 7, plus n = r₁ + r₂); at or above 1/9 it is **one** at odd n (F = 2) and **two** at even n (F = 1, 3). *(These are counts of systems in the sense of §6.3(a); the raw 164 and the 66 remain the right numbers for how many shapes are* feasible*, which is what §6.1 sizes.)*

#### 6.5 The dichotomy, and where the conditionality enters

**Why conditionality is unavoidable once ω(n) ≥ 3.** Every block must have size ≍ n, so there are boundedly many. A p-characteristic block of size c needs a twist of order d ≥ δ₀n²/c to contribute at all (§6.2), and Lemma C requires its twist to be coprime to the foreign translation orders (block rotations impose nothing, §3.2.3). Distinct p-characteristic classes are *not* mutually constrained — Part E's diagonal generator carries all their twists at once (§6.2) — but two classes of different sizes are capped by the smaller one, at δ ≤ 1/(p+1)². Either way it pushes hard towards three escapes:

- **all blocks the same size** — one diagonal C_{c−1}, cyclic, with the top q-group coming free from permuting the blocks. This is n = F·c, the multiplicative engine, unconditional and available at every non-prime-power n — what is scarce is not the shape but a small cofactor (§2.1);
- **a block of 2-power size** — then c − 1 is odd and can sit cyclically beside C_{r−1} without demotion. This is what n = 551 = 256 + 167\* + 128 exploits, and §4.3 counts at O(n/log n) values;
- **demote one block's multiplicative group into the top q-group** — then Γ/Γ₁ = C_t must be a q-group, so t = (r−1)/d must be a prime power. That is the Sophie Germain condition, and it is where the conditionality enters.

Read this way η = 2/d is not an efficiency knob but **the price of using blocks of unequal size at all**, and the dichotomy explains why no unconditional family with ω(n) ≥ 3 has ever appeared in the computed table: from constructions of this shape, none can.

**Hence the shapes with no foreign part drop from the asymptotic statement, and the reason is a bounded cofactor rather than a bounded ω(n).** In the single-class case the argument is one line from §2.1's identity: δ_S2(n) = (Q(n) − 1)/(n − 1), so δ_S2 ≥ δ₀ holds exactly when Q(n) ≥ δ₀·n — that is, when n lies in the finite union ⋃_{F ≤ 1/δ₀} F·{prime powers}, a **density-zero** set. A shape of several matching classes and no foreign part is no better off, n being a sum of bounded multiples of prime powers. **A fused class beside a foreign prime is entirely different**: n = F·c + r\* needs c a prime power and r prime, a condition on n − r and not on n, available at positive density for every F — it is the odd-n carrier of §3, and it stays in the covering set. The table says the same: fused winners — winners with any F > 1 — are 59.4% of [6, 10⁶], of which the single fused class S2 is 13.5% and *falling* (34% at the 2,600 frontier, 16.5% at 159,027) while the fused-plus-foreign share is 45.9% and *rising* (27%, then 42.7%). This is what licenses §6.4's N_foreign count and what the old "purely additive" count got wrong.

> **The old form of this argument gated the shape on ω(n) ≤ 2, and that is no longer even true**, let alone the reason: after the entangled-generator correction F need not be a prime power, and n = 78 = 6·13 is a three-prime witness at F = 6. The conclusion is unchanged and the route to it is shorter.

**In census terms** — with the caveat of §6.3(a) — the disjunction ranges over S3 and S7 at F = 2 (with F = 4 at n ≡ 11 and F = 3 at n ≡ 2, 8 mod 12; S4 is dominated by the fused rung at every c, §3.2.3), plus their higher-k analogues; S2 drops with the fusion shapes, and S6 through S10 either cannot occur or are supply-limited past the point of mattering (§4).

#### 6.6 The covering statement, and when it collapses to a single system

*Lean: the covering statement, with the F-bounds and two-foreign ceilings of §6.4, is `lean/Cover.lean` (`cover_hyp`, `cover_25`, `cover_16`, `cover_9`), stated for B_safe, with closed floors at 1/25 (`cover_25_closed`: the line itself, which the floor conjecture's δ(n) ≥ 1/25 needs), 1/16 and 1/9; `lean/Part0Mu.lean` restates it with the floor on μ\* itself (`cover_mu`, `cover_foreign_mu`). `lean/CoverDensity.lean` drops the no-foreign-part escapes outside O(x/log x) exceptions. See `lean/README.md`.*

> **μ\*(n) ≥ δ₀·C(n,2) for most n  ⟹  for most n, at least one of a finite explicit set of Bateman–Horn systems is solvable at n** — the set being the feasible shapes **with a foreign part** (Σ√F_i ≤ δ₀^{−1/2}), of the parity of n, not locally obstructed at n's residue class; and, for δ₀ ≥ 1/25, the far shorter list Proposition 1 of `ladder-completeness.md` leaves: n = F·c + r for F ≤ 15 of the parity opposite to n's (F even at odd n), plus the two-foreign systems wherever they reach δ₀ (S6 up to 1/9 at even n, S11 up to 1/16).

At the conjectured floor that is **37 feasible systems at odd n and 29 at even n, which Proposition 1 of `ladder-completeness.md` reduces unconditionally to 12 and 13** — the F·c + r systems of n's parity for F ≤ 15 plus the two-foreign systems (§6.4; the count depends on the floor — strictly between 1/16 and 1/9 it is 4 at odd n and 5 at even n, at or above 1/9 1 and 2 — so quote it against a stated δ₀). It is a covering statement, and weaker than any single system being solvable — which is why the route ordinarily yields robustness rather than sharp prime theorems, and why the ladder survives individual systems failing: §3.3's local obstructions kill particular systems in particular residue classes without touching the conclusion, because another shape covers those n.

**But the disjunction collapses when δ₀ is set just below a class ceiling.** The shapes' ceilings are known and separated, so **a floor just under δ_c admits only the shape that attains it**. At n ≡ 11 (mod 12) the surviving shape is the F = 4 rung at 7 − 4√3 = 0.071797. The next one down is **not** S4's (5 − 2√6)/2 but the rung at (2 − √3)/4 = 0.066987, which both halves of the class reach twice over — **F = 2 at η = 1/6 and F = 6 at η = 1/2**, equal by cap_F(η) = cap₁(Fη)/F, as §3.3.5 records — so the usable margin is only **ε < 0.0048**, a quarter of what the gap to S4 would suggest. That is a real weakening of this route: the separation it needs is now of the order of the difference between two adjacent fusion counts rather than between a fused and an unfused shape. The conclusion is

> for most n ≡ 11 (mod 12), **the system n = 4c + r with c a prime power, r prime and r − 1 = 6q^e for a prime power q^e, is solvable with c/n near (2 − √3)/2** — *the clause "c ≡ 3 (mod 4)" has been dropped (the twist is full at any c, §3.2.3), and the residue widened from 23 mod 24 to 11 mod 12 since the two halves are now equal*

— one system, not a disjunction. Three caveats:

- **The density-zero families must be excluded by hand**, being bounded by no class ceiling: n a prime power (S1), a bounded cofactor n/Q(n) ≤ 1/δ₀ (S2 — not ω(n) = 2, §4.1), and the escapes of §4.3 — c a power of 2, c or (r−1)/2 a power of 3, and r = 2^a·u + 1 with u small. Each is O(n/log n) or thinner, so "most n" survives, but the statement is about the complement of an explicit sparse set.
- **The gap between consecutive ceilings bounds ε**, and it is not uniform: 0.0048 at n ≡ 11 (mod 12) — the gap from 7 − 4√3 down to (2 − √3)/4, as computed above — while at n ≡ 3, 7 (mod 12) the ceiling is rung B at η = 1/2 and the gap to the next rung down, cap₄(1) = 1/9, is ε < 1/8 − 1/9 ≈ 0.0139 — wider than at class 11, not absent. *(The identity cap_B(1/4) = cap_C(1/2) is arithmetic between two values neither of which is that class's ceiling, so it is not a tie condition and does not block the collapse; §3.3.5's box says why.)* Any ε quoted here must name the rung it is measured to, since the runner-up differs between a class's two mod-24 halves even where its value does not.
- **It is conditional in the direction that matters.** The hypothesis is a lower bound on μ\* that we do not have; the argument shows that *if* the floor conjecture holds just under a class ceiling, the arithmetic consequence is sharp. That is a statement about the strength of the conclusion, not evidence for it.

So: **the route yields robustness at floors well below the ceilings, and sharp single-system statements at floors just beneath them.** The closer δ₀ sits to a class ceiling the stronger the arithmetic and the harder the hypothesis — worth stating because it identifies which floor conjecture would be worth proving. A floor of 1/25 gives a 12-way disjunction at odd n (4 strictly above 1/16); a floor just under 7 − 4√3 at n ≡ 11 (mod 12) gives a single Bateman–Horn system. *(A floor of that second kind is what §6.9's conditional theorem supplies, for almost all n — a link rather than a bridge, the two subsections answering different questions under one framework.)*

#### 6.7 The other direction: what a floor forces arithmetically

*§6.6 runs the implication backwards to **systems** — a floor makes some member of a finite explicit list solvable. This subsection runs it backwards to **arithmetic**, and the result is a statement of the same shape as the rungs of §3.6's shifted-prime ladder. It is `enumeration-proof.md` Proposition F.4.*

> Suppose μ\*(n) ≥ δ₀·C(n,2) for all large n. Then for each such n, **at least one** of: **(a)** n = M·p^b for a prime power p^b with M ≤ 1/δ₀ (up to 1 + O(1/n)); or **(b)** there is a prime **r ≥ δ₀(n−1)/2** with a **prime-power divisor Q of r − 1** satisfying **(r − 1)/Q ≤ D(δ₀) := 2(1 − √δ₀)²/δ₀**, and n decomposes with r as a part. Integers of the form (a) have density zero, so **(b) holds for almost all n**.

**What makes a converse available at all** is that the score is a *minimum* over orbitals, so every part must clear δ₀·C(n,2) on its own; a part does that only by being large **and** carrying a large twist. For a foreign part, r·Q ≥ δ₀n(n−1)/2 with r ≤ n forces Q ≥ δ₀(n−1)/2, and Q | r − 1 ≤ n − 1 then bounds the cofactor by 2/δ₀ — the crude form. Dividing by Q instead of bounding r ≤ n sharpens that: the cofactor is controlled by r's *share* of n, and a configuration with a foreign part has another part of support > √(δ₀n(n−1)), so r ≤ n − √(δ₀n(n−1)) and the bound improves to **D(δ₀) = 2(1 − √δ₀)²/δ₀** (`ep` F.4).

**The dependency, and why the two branches are not symmetric.** Branch (b)'s content is entirely in the word *prime-power*: with Q merely a divisor of r − 1 the statement is vacuous, since Q = r − 1 always works. What confines a **foreign** twist to a prime power is Lemma B′ — AGL(1,r) is nonabelian, so the translations occupy the abelian cyclic layer and the twist is pushed into the top q-group. A **matching** class has no such confinement: its twist is any divisor of c − 1, drawn from the cyclic layer, and may be the full c − 1. *That is why (a) has to be a genuine alternative rather than a weakened form of the same conclusion* — at n = M·p^b the multiplicative engine reaches density ≈ 1/M with no shifted-prime input at all. The layer asymmetry is doing all the work here, and layer-assignment claims have the worst record in this framework (`pending-checks.md` T8), so the reliance on B′ is worth keeping visible even though B′ is proved.

**The "almost all" is load-bearing rather than a hedge, and it is the only thing standing between (b) and vacuity.** Branch (a) is the all-matching case, and it constrains n itself: every class needs c_i > δ₀(n−1), which forces **n = M·p^b with M ≤ 1/δ₀**. Such n have density zero, so (b) covers almost all n — but the decay is slow, of order H_M/log n, and the surviving share is large. Branch (a) is the multiplicative engine's own branch, so by §2.1's identity δ_S2(n) = (Q(n) − 1)/(n − 1) the n it covers at a floor δ₀ are exactly those with Q(n) ≥ δ₀n: at δ₀ = 1/25 and n ≤ 10⁵ that is **43.0%** of integers (43.5% on the divisor form, the two differing by the endpoint convention). So branch (a) is not a sparse technicality at any computable range — it is where the framework needs no shifted prime at all, on nearly half of all n. **So there is no unconditional statement here, only an almost-all one:** at the multiplicative n the framework genuinely needs no shifted prime, and any claim that some weakened divisor condition still holds there would be empty, the twist being an arbitrary divisor.

> **Measured against the table, and the constant that comes back is 12.** Across all 921,265 rows of [6, 10⁶] the three predicted inequalities hold without exception: (r − 1)/Q ≤ D(δ) at all **796,763** foreign primes in winning witnesses, and the crude 2/δ with them, r ≥ δ·n at every one — the sharper form, see `ep` F.4's box for why that is not the Proposition's own inequality — and M ≤ 1/δ at all **124,502** rows with no foreign part, branch (a) being keyed on the absence of a foreign block rather than on a part count (`converse_check.py`, in R1). Two of the tightest cases are worth naming. The all-matching bound is essentially *attained* at n = 999,958 = 2·499,979, ratio 0.999999 (0.9996 at n = 2594, the tightest case of the 2,600-frontier table) — the same row §6.1 finds sitting on the feasibility boundary, so two constraints derived by different routes bind at once there. And the largest cofactor (r − 1)/Q occurring anywhere is **exactly 12**, at n = 221 with r = 157, Q = 13. That is (BCG)'s own d ≤ 12, reached from the other direction and with no reference to it: the hypothesis's constant is not an artefact of how it was written down but the value the optima actually use. *(The linearity inequality r ≥ δ·n carries no comparable slack: r ≥ n√(δ(n−1)/n) holds outright, and δ < 1/4 at any configuration with a foreign part turns that into r ≥ 2δn, so the measured factor 2 there is arithmetic rather than headroom — see `ep` F.4's box.) The Proposition's cofactor bound is meanwhile loose by a factor ≈ 2.2 against that* — at the verified floor 0.046210 it gives D(δ₀) = 2(1 − √δ₀)²/δ₀ = 26.7 where 12 suffices (at the conjectured 1/25 it gives 32; the round trip below is quoted at other δ₀ again, so each use names its input) — which is where a further sharpening would start. (Note the slack figure tracks the *floor*, so it is range-dependent on any correct table and a change in it is not a finding.)

> **Why a Zhang-style route does not shortcut this.** The condition is to Sophie Germain what bounded prime gaps are to twin primes (§6.8 makes the parametrisation precise), which invites the hope that a GPY/Maynard argument could deliver bounded D directly. It cannot. Those methods prove that at least 2 of k linear forms are prime **without specifying which**, harmless for bounded gaps because the forms n + h_i are interchangeable — any two give a gap. Here the two primes are asymmetric: one must divide the other minus one. Being handed two primes among {n, 2n+1, …, Dn+1} is useless if n is not one of them, the large prime-power divisor of r − 1 having to come from n itself. A prime at a *designated* form is the twin-prime barrier, which those methods route around rather than break.
>
> **Why no choice of forms helps: the good-pair graph is triangle-free.** The obstacle is structural, not a matter of picking the wrong forms. Take any k polynomial forms f₁(n), …, f_k(n), nonconstant and positive for large n. Call the pair (i, j) *good* if the relation holds identically: f_j − 1 = d·f_i^a for a bounded positive cofactor d and some a ≥ 1.
> - *Orientation.* Orient each good pair i → j. This is acyclic, since f_j > f_i for large n. So a triangle in the good graph would have to be transitive: i → j, j → l and i → l.
> - *No triangles.* Such a triangle would give e·f_j^b = f_l − 1 = c·f_i^s. But f_j = d·f_i^a + 1 ≡ 1 (mod f_i), so f_j is coprime to f_i as a polynomial, and f_j^b cannot divide c·f_i^s for b ≥ 1. So **two good steps never compose into a good step**: the relation is not transitive, unlike differences of translates.
> - *Large independent sets.* A triangle-free graph on k vertices has an independent set of size ≫ √(k log k), by the Ramsey bound R(3, t) ≍ t²/log t.
> - *Maynard's guarantee misses it.* Maynard–Tao give m ≍ log k of the forms prime, for infinitely many n. To force a good pair among them, every m-set of forms would need to contain a good edge, so the good graph's independence number would have to be below m. It is at least of order √(k log k), so the guaranteed primes can always all lie in an independent set. **Hence "at least m of k forms prime" never yields a bounded-cofactor pair, whatever the forms.**
> - *Contrast.* For translates n + h_i the good graph (bounded gap) is complete, so any two primes suffice.
> - *What the reduction needs instead* is a disjunction over designated pairs: at least one of a list of specified pairs is simultaneously prime. This section already reduces a density floor to "at least one of a bunch of systems is solvable". The argument above shows why the further step, to a "some of many forms" statement, fails for relations of this kind.
> - *Scope.* This covers pairwise relations only. Systems with three primes and mixed conditions (divides, does not divide) are, if anything, harder, and are not treated. It rules out Maynard-type output as it stands, not a future sieve result that designates which forms are prime, which would break parity.

**The multiplicative half of (b) isolates as a standalone statement with no reference to n**, which is §6.8's subject. What cannot be isolated is (b)'s second clause — *n decomposes with r as a part* — a Goldbach-type condition on n; the literature supplies that coupling, but at a price in density that §6.8 sets out.

**So (BCG) and a density floor are equivalent up to constants — with the factorisation above as the fine print.** The round trip is stated here at the **note's** constant: (BCG_{1/5}) supplies r − 1 = dq with d ≤ 12 and q prime — a prime factor of *linear* size — and yields δ₀ = 1/350; the converse takes δ₀ back to a bounded cofactor, so it returns **D ≤ 630** rather than d ≤ 12. *That factor ≈ 52 is an artefact of which δ₀ is fed in, and it is the loosest available choice:* at the conjectured floor 1/25 the same converse returns D ≤ 32, a factor ≈ 2.7 (which is the form `enumeration-proof.md` F.4 quotes, against a measured maximum cofactor of 12), and at the asymptotic ceiling 7 − 4√3 it returns D ≤ 14.9, a factor ≈ 1.24. **The round trip is therefore much tighter than the headline 700 suggests, and any quotation of it should name the δ₀ it used.** **Four differences survive the round trip, and naming them is what keeps "equivalent" honest:**

- the converse yields a prime-**power** divisor where the hypothesis supplies a prime;
- it holds for **almost all** n, matching (BCG-AA) rather than (BCG-AL);
- the cofactor loosens, by a factor between ≈ 1.24 and ≈ 52 depending on the δ₀ fed in;
- what comes back is (BCP) *together with* a per-n additive clause — which is to say (BCG), by the identity of §6.8 — and not a single n-free statement; **(BCP) alone is strictly weaker**, and §6.8(iv) makes the gap precise: at a polylogarithmic ρ it reaches n^{2−ε} for almost all n on its own, and the residue is a bounded-cofactor condition on the **companion** n − r.

**What does not degrade is the shape of the statement** — a shifted prime with a large prime-power divisor at *bounded cofactor*, rather than at exponent θ < 1. That is exactly the quantity §3.6's ladder measures, and exactly where Elliott–Halberstam stops short. So the framework is not merely *implied by* a shifted-prime hypothesis: at the θ = 1 end it **demands** one, which is the strongest available reason to think no substantially weaker arithmetic input can deliver a positive density floor.

#### 6.8 Hypothesis (BCP): the multiplicative half as a standalone statement

*Branch (b) of Proposition F.4 is, stripped of n, a statement about a set of primes. Fixing its parameters rather than quantifying over them is what lets the four claims below each name which version they concern.*

> **The name, and what it buys.** **BCP = bounded-cofactor primes**, sharing its first two letters with **BCG = bounded-cofactor Goldbach** (§3.5) because it *is* that hypothesis with the additive clause deleted. The two names now display the relation the prose has always asserted:
>
> > **(BCG) = (BCP) + the additive clause, per n.**
>
> — clause 3's bounded cofactor d ≤ 12 is common to both and defines S_D below; clause 1's decomposition n = F·c + r is what (BCG) has and (BCP) does not. **(BCP) is therefore strictly weaker**, which §6.9 turns into a precise gap.
>
> *And (BCP) takes no -AL / -AA suffix, which is informative rather than an omission.* (BCG) needs one because it quantifies over n, and the uniformity trap of §3.5 lives in that quantifier; **(BCP) has no n in it**, so the trap cannot arise there. The absence of the suffix marks exactly where the difficulty sits — in the additive clause, not in the cofactor condition. *(The label was **(SP)** until 2026-09, for "shifted prime". S_D is still the shifted-prime set and the phrase is kept throughout, so the pointer to the Erdős–Pomerance–Shparlinski literature survives in words; what changed is that the label now carries the structural relationship instead of the provenance.)*

Write **Q(r)** for the largest prime-power divisor of r − 1, and fix three parameters: an integer **D ≥ 1**, a window ratio **c ∈ (0,1)**, and a positive function **ρ**. Set

> **S_D = { r prime : (r − 1)/Q(r) ≤ D }.**

> **Hypothesis (BCP_{D,c,ρ}).** For all large x, **|S_D ∩ [cx, x]| ≥ ρ(x)·π(x)**.

**The window is in the definition rather than derived from a cumulative estimate, and that is deliberate.** The coupling needs members of S_D inside a window proportional to n — branch (b) puts r in [δ₀(n−1)/2, n] — and a cumulative *lower* bound does not deliver one: it is compatible with S_D being empty on [x/2, x] and dense below. Recovering a window count from cumulative counts means bounding the difference |S_D ∩ [1,x]| − |S_D ∩ [1,cx]| below, which needs a lower bound at x **and an upper bound at cx** — the relationship the prime number theorem has to Bertrand's postulate, where the two-sided asymptotic yields π(x) − π(cx) ≫ x/log x and no one-sided statement does. Stating the hypothesis in window form keeps that content while leaving **ρ a genuine lower bound**: (BCP_{D,c,ρ}) weakens as ρ shrinks, as c falls and as D grows, so the three parameters index a real family. *(Written as a cumulative asymptotic equality instead, ρ would be pinned to one function and the statement would be a single assertion rather than a family — which is the version to avoid.)*

*A structural remark on D.* Cofactors are essentially even: an odd d needs Q(r) = 2^k, so r = d·2^k + 1 is Fermat-like and such r are very rare — among S_12 below 2·10⁶ the odd cofactors d = 1, 3, 5, 7, 9, 11 contribute 5, 6, 4, 3, 5 and 2 members against 7,755 at d = 2 alone. So D is in effect a bound on the even cofactors, and (BCG)'s d ≤ 12 permits six of them.

**(i) Bounded multiplicative gaps are the weakest case: ρ = 1/π(x).** "Every interval [x, Λx] contains a member of S_D" is exactly **(BCP_{D, 1/Λ, 1/π(x)})** — the window ratio is c = 1/Λ and the requirement is one member, not a proportion. Everything below is stated against this baseline.

**(ii) A density floor implies that baseline, with one constant in both roles.** If μ\*(n) ≥ δ₀·C(n,2) for all large n then **(BCP_{D, c, 1/π(x)}) holds with D = D(δ₀) = 2(1 − √δ₀)²/δ₀ and every c < δ₀/2**. Branch (b) supplies a member of S_D in [δ₀(n−1)/2, n] for almost all n; if the window [cx, x] held none, then every n whose whole r-range sits inside it fails (b), and those n fill [2cx/δ₀, x], an interval of positive proportion, which branch (a)'s O(x/log x) integers cannot cover.

> **The strict inequality is the whole of the argument, not a tidying.** At **c = δ₀/2** exactly, an n has its r-range inside the window only if n ≤ x and n ≥ x + 1 — no such n exists, the emptiness implies nothing, and the claim is *unproved at its own endpoint*. Any c < δ₀/2 opens the range to a positive proportion of [cx, x] and the argument runs. So 1/c and 2/δ₀ coincide up to a factor **slightly above** 1 rather than exactly 1, which is the honest form of "one constant in both roles"; D is the separate quantity D(δ₀) = 2(1 − √δ₀)²/δ₀, smaller than 2/δ₀ and not tied to the window at all.

**(iii) Empirics and Bateman–Horn support far more than the baseline: ρ(x) ≍ 1/log x.** The count of r = dQ + 1 with Q a prime power is a Bateman–Horn system for each admissible d, predicting |S_D ∩ [cx,x]| ~ C_D·(li₂(x) − li₂(cx)) with C_D a singular-series sum over the admissible cofactors — hence **ρ(x) = (κ(D,c) + o(1))/log x**. Measured at x = 2·10⁶: κ ≈ **0.700** and **2.285** at (D, c) = (2, 0.04) and (12, 0.04), and **0.333** and **1.080** at c = 0.5, each stable to about 1% across x = 10⁵–2·10⁶. The D = 2 cumulative case is a clean check on the *prediction* rather than on the framework — it is Sophie Germain, whose constant should be 2C₂/2 = C₂ ≈ 0.660 after the r ≤ x versus q ≤ x/2 halving, against 0.692 measured. So the supported hypothesis exceeds the baseline by a factor of order x/log³x.

**(iv) What (BCP) at that ρ would give, and where the obstruction actually sits.** With ρ(x) ≍ 1/log x, the route back is the exceptional-set argument of Shparlinski's Theorem 2, which converts a set of shifted primes with large Q into a statement about almost all n — supplying branch (b)'s additive clause. **Read against the proof, the density question answers *yes*, and the obstruction is somewhere else entirely.**

*What the machinery runs on.* Shparlinski's Theorem 2 has as its engine Balog–Sárközy's sumset theorem: for **arbitrary** sets 𝒜, ℬ ⊆ [1, N] with #𝒜·#ℬ ≥ cN log²N, some difference has a prime factor ≫ (#𝒜#ℬ)^{1/2}/log N. Shparlinski plays the exceptional set ℰ against the input set ℛ and reads off #ℰ ≪ x^{2γ}log²x / #ℛ. **The input set enters through its cardinality and nothing else** — no equidistribution, no arithmetic progressions, no circle method.

*So thinness costs one logarithm, not the argument.* At Baker–Harman's #ℛ ≫ x/log x the bound is x^{2γ−1}log³x; at an S_D-type input of relative density 1/log x, #ℛ ≫ x/log²x, and it becomes **x^{2γ−1}log⁴x** — still o(x) for every γ < 1, still polylogarithmic at γ = 1/2. A cardinality hypothesis divides straight through, so ρ ≍ 1/log x is *not* one logarithm short of what this machinery consumes.

*What blocks it is the companion exponent, and it blocks at every input density.* The certified prime factor is capped by (#ℰ·#ℛ)^{1/2}/log x ≤ x/(2√2·log x), which is **sub-linear** — so γ = 1 is unreachable even with a full-density input, the exceptional bound x^{2γ−1}log³x being vacuous there. Now match this against a floor: min{p²k, pkr, qr} ≥ δ₀n² forces p ≥ δ₀n with k ≤ 1/δ₀, i.e. the **companion** n − r must itself have a linear prime factor at bounded cofactor. That is the α = 1 endpoint condition again, on the other side of the equation, and the sumset sieve certifies neither the linear size nor any cofactor bound.

> **The clean demonstration: feed the endpoint set in and nothing improves.** Run Shparlinski's Theorem 2 with ℛ = S_D itself, under (BCP) at any polylogarithmic ρ. Then q ≥ (r − 1)/D is linear in r, so the r-side term qr ≫ n²/D reaches Ω(n²) — and the min is still pinned at p²k ≈ n^{1+γ} by the companion. Substituting the endpoint hypothesis on the input side buys **nothing** on the exponent, which localises the whole of (BCG)'s difficulty in the companion clause rather than in S_D's thinness.

> **Which conjecture this is a consumer of.** The only congruence-sensitive input in the whole route is a statement about the single class **1 (mod Q)** — unsurprisingly, since `Q | r − 1` is exactly the condition for AGL(1,r) to carry a twist of order Q, and no other residue class corresponds to a subgroup. That specialisation of Elliott–Halberstam is strictly weaker than EH proper and is where all unconditional progress past level 1/2 lives; it is also what Baker–Harman's α measures. But **it fails at the endpoint exactly as EH does** (Friedlander–Granville, *Limitations III*, for every fixed residue), which is why (BCG) and (BCP) have to be counting statements rather than equidistribution ones. `shparlinski-constants.md` §7.5.

*The constants behind this are worked out separately.* `shparlinski-constants.md` carries the argument with the polylogarithms and window constants written out — including the objective function itself, where BBKN's `min{p²k, pkr, qr}` is stated up to constants and two of its three terms differ from the true orbital sizes by a factor near 2 — it is a standalone, lightly audited working note, not part of the main line — and its quantitative form is the useful one: the machinery certifies a companion factor `p ≫ n/(log n)^{3/2}` at a constant-density input and `p ≫ n/(log n)²` at ours, against the `p ≥ δ₀·n` a floor needs. **Thinness costs half a power of log; the endpoint costs two.**

*The conditional this does yield, which is worth stating positively.* **(BCP_{D,c,ρ}) at any ρ ≍ 1/log^C x implies f(n) ≫ n^{2−ε} for almost all n, for every ε > 0**, with exceptional set O(x^{1−2ε}log^{C+3}x) — the ladder's limiting exponent, almost-all, from the bounded-cofactor hypothesis alone and with no Baker–Harman input. What it does not give is Ω(n²), and the gap between them is exactly the companion endpoint.

*How thin S_D is, in the currency the counting actually uses.* Counted inside the integers rather than inside the primes, and measured at x = 2·10⁶: the primes have density 0.0745 ≈ 1.08·(1/log x), the Baker–Harman set 0.0253 ≈ 0.37·(1/log x), and **S_12 0.0127 ≈ 2.67·(1/log²x)** — the twin-prime order, one further logarithm down. For the cardinality-only argument of (iv) that costs one power of log x in the exceptional bound and nothing else. It matters against a *different* tool, named below.

*Which requirement belongs to which route — the correction that matters most here.* Equidistribution in arithmetic progressions is what a **circle-method** route would need: major arcs are built from the distribution of the summand sets, minor arcs from an exponential-sum bound, and (BCP_{D,c,ρ}) as stated supplies a count and nothing else, so it would be insufficient for that route however large ρ was. **§6.9(c) now settles that in the strong form** — a cardinality bound at exactly this scale is not merely unused by the major arcs but demonstrably insufficient, by an explicit set of primes at the (BCP) count for which almost all n are unrepresentable — *for sets treated as arbitrary*. For the actual S_D the question stays open, since the counterexample's concentration is unconditionally ruled out by sieve upper bounds; §6.9(c)'s table keeps the three statuses apart. **Shparlinski's Theorem 2 is not that route** — Balog–Sárközy is a sieve-based sumset theorem whose hypothesis is a pure cardinality condition, so no equidistribution clause is required for the argument of (iv). What *does* have a density appetite is the endpoint tool: to certify a **linear** prime factor, hence a bounded cofactor, the available result is Sárközy–Stewart's dense-sumset theorem, which wants **positive density in the integers on both sets**. S_D at ≈ 1/log²x is two logarithms short of that — and this is the honest form of the "density" obstruction, sitting at the endpoint rather than at ρ ≍ 1/log x. The heuristic count of representations n = c + r with r ∈ S_D remains ≫ n/log³n, and the window is not a difficulty either — at c = 0.04 it holds 92.5% of the cumulative count against 94.7% for the primes (both at x = 2·10⁶, on the same cutoff).

> **What the ladder actually runs out of, and it is not density.** This is the second reason §3.6's ladder stops short of a constant, independent of the level-of-distribution barrier recorded there — but the two quantities to keep apart are the **input** set's α and the **output** exponent γ. Raising α toward 1 thins the input set, and (iv) shows that costs one power of log x in the exceptional set and nothing more. What is capped is γ: the sumset sieve certifies only a sub-linear prime factor in the companion, at any input density, so it delivers n^{1+γ} with γ < 1 and never Ω(n²). So n^{2−ε} and Ω(n²) are not adjacent points on one scale, and (BCP) at ρ ≍ 1/log x sits in the gap — reaching the first for almost all n while the second waits on a linear-factor-with-bounded-cofactor statement about the companion.
>
> **What decides the reach, stated positively (§6.9(d)).** The completed circle-method route consumes only the input set's *cardinality* on the minor arcs and its *exact local densities* on the major arcs, and no level of distribution anywhere. So the discriminating property of a hypothesis in this family is **whether it pins local densities**, not how thin its set is: a cardinality bound fails at any density, an exact local structure succeeds at ≈ 1/log²x. That is why the honest reading of the obstruction is the companion clause and not S_D's thinness, and it is the same conclusion (iv) reaches by a different road.

#### 6.9 The circle-method route: what it settles, and with what standing

*This section reports a companion working note, `bcp-to-floor.md`, which carries out the route §6.8(iv) identifies as the one a positive-density conclusion would have to take. The findings are tiered by standing, deliberately: two of them are arithmetic and hold whatever becomes of the note's analytic half, one is an elementary counterexample, and the last is a conditional theorem with one reader. Reading them at a uniform level of confidence would be a mistake in both directions.*

**(a) The window optimum is this document's ceiling formula. [ARITHMETIC — independent of the route.]** Optimising the note's reduction over its window gives the constant `δ(k,d) = 1/(√k + √(d/2))²` for a configuration of `k` fused blocks with foreign cofactor `d`. That is **`cap_k(2/d)` identically** — §3.3.5's cap at `F = k`, `η = 2/d` — and the balance point matches `x*` cell for cell. This is a fact about the two formulas, verified algebraically and at all six cells; it does not depend on the circle method, on (BH-SW), or on any step the note takes on citation.

**(b) The two derivations select the same (F, d) at every residue class. [ARITHMETIC.]** More than the formulas agreeing: the note's grid assigns `(1,2)` at `n ≡ 0, 4, 6, 10`, `(1,6)` at 2, 8, `(2,2)` at 1, 9, `(2,4)` at 3, 7, `(2,6)` at 5, and **`(4,6)` at 11** — matching §3.5.3's clause 3 in every cell, including the load-bearing `F = 4`. The two routes share no input. This document's assignment comes from enumerating which Oliver chains exist; the note's comes from solving a congruence for a circle-method window, and its constraints are conditions on `r − 1`'s divisor structure. **So the mod-12 keying is intrinsic to the arithmetic of `r = dQ + 1`, not an artefact of how either table was built** — which is why §3.5.4's gotcha about the shared modulus now stands in a weakened form rather than as stated.

*Qualified 2026-10-17 (`bcp-to-floor.md` §3, §9).* The note's objective is symmetric under k ↔ d/2, and widening its grid to k = 3 shows that at **classes 2 and 8 the analytic optimum is a tie**: (3,2) reaches the same `(1+√3)^{−2}` as (1,6). So the accurate statement is that one of the analytic optima matches clause 3 in every cell, and it is the unique optimum in the other ten, including (4,6) at class 11. This document's enumeration does admit F = 3 at d = 2 there, at the equal cap cap₃(1) = cap₁(1/3): §3.3.5 records S7 at F = 3 with a safe-prime foreign block as a co-attainer of the ceiling at n ≡ 2, 8 (mod 12), and the census has it winning 68,927 rows. So the analytic tie at classes 2 and 8 is matched by a tie in the shape space, not merely compatible with one.

**(c) (BCP) as a statement about arbitrary sets is refuted; for the actual S_D it remains open. [ELEMENTARY, and the three-way status is the point.]** The note constructs, at exactly the (BCP) scale, a set of primes concentrated in one class mod `m` with `φ(m) ≍ log x` for which almost all `n` are unrepresentable. So:

| statement | before | after |
|---|---|---|
| (BCP) suffices, treating S_D as an arbitrary set of that cardinality | open | **refuted** |
| (BCP) suffices for the actual S_D | open | **open** |
| the obstruction is the companion exponent, not S_D's thinness | §6.8(iv) | unchanged, reinforced |

The middle row is the one to keep. The counterexample's structure is **unconditionally absent** from S_D — Selberg/Brun–Titchmarsh upper bounds for the pair `{Q, dQ+1}` in a residue class cap its concentration well below the (BCP) count — so what is refuted is the *generic* implication, and the route that survives is transference against the sieve majorant (`pending-checks.md` A25). **Reading (c) as "we now know (BCP) does not suffice" would overstate it in precisely the direction the note is careful about.**

**(d) The division of labour, sharpening §6.8(iv).** In the completed route the minor arcs consume **only the cardinality** of the input set, the major arcs consume the hypothesis's **exactness** about local densities, and no level of distribution is consumed anywhere. This is (iv)'s finding reached independently, and it sharpens the moral: what decides whether a hypothesis in this family can reach a constant is **whether it pins local densities**, not how thin its set is. A cardinality bound at any density fails; an exact local structure at the same density succeeds.

**(e) The conditional theorem, cited rather than restated. [ONE AUTHOR, ONE INDEPENDENT READER; NOT REFEREED.]** Assuming Bateman–Horn for the four pairs `{Q, dQ+1}`, `d ∈ {2,4,6,12}`, with Siegel–Walfisz uniformity to polylogarithmic moduli — the note's (BH-SW) — the route yields, for almost all `n`, `μ*(n) ≥ (δ(n mod 12) − ε)·C(n,2)`. By (a) and (b) those constants are this document's ceilings, so the conclusion is **not** "a positive constant that beats 1/25" but

> **almost all n attain their own class ceiling, up to ε** — the exact asymptotic half of §5's floor conjecture, meeting the ceiling from below, with binding constant `7 − 4√3` at `n ≡ 11 (mod 12)`.

**Its standing, which should travel with it.** One pass and one reader; two steps used on citation rather than rewritten (a Vinogradov dilation lemma, the Siegel–Walfisz major-arc manipulation); the singular-series completion sketched for squarefree `q` only; the reduction's orbital structure verified by enumeration at five `(p,k)` pairs rather than proved in general; and its constants re-derived once, after an error of a factor 2 in the foreign orbital was found and corrected. The direction and the shape of the conclusion are what to rely on; a second reading is filed as `pending-checks.md` A27 and is worth more now that (a)–(d) are quoted here.

*In §3.5.3's names this is the implication **(BH-SW) ⟹ (BCG-AA)**, and the statement there carries the same standing as this paragraph rather than the standing of the surrounding clauses.*

---

## 7. What this says about the open problems

**The odd-n route above 1/9 is refuted.** It asked for a constant above 1/9 bounding δ from below on odd n, so Theorem E.1 would settle the collapse there wholesale. No such constant exists: a substantial share of the odd n in the computed table have δ(n) < 1/9, and these are exact values of μ\*, not shortfalls of any family. Worse, the share **grows** across the range. **⟦REQUOTE-ON-EXTENSION⟧** *The shares themselves are table outputs and move with it; the trend is what closes the route, and it is what to read off the rerun.* The route is closed permanently; Open Problem 8(b) is settled above 1/25 by Theorem E.5, and below 1/25 has no route through a raised odd-n guarantee.

**Open Problem 1** stands, and its second face is now closed. As stated it asks whether a family with different *local* structure can beat the ℓ = 2 and ℓ = 3 efficiency losses, which obstruct these families rather than μ\* itself. The subsidiary question — whether a shape determines a single Bateman–Horn system — turned on whether unequal matching sizes are admissible, and §6.2 settles that they are, at every p, since Part E's diagonal generator makes coprimality between distinct p-part twists unnecessary. What keeps them out of the accounting is the density ceiling 1/(p+1)², which makes them escapes rather than competitors. So Open Problem 1 is about lifting the obstructed residues and nothing else; the one standing check is p = 2 and p = 3 against the low-density tail. Since both systems already supply ~n/log³n representations wherever soluble, no strengthening of sieve input helps — this is a question about mechanisms.

**Open Problem 8(a) (k ≤ 3)** is the statement that the four-class cap 1/16 is never the best available, which needs ω(n) ≥ 3 together with no good two- or three-class representation. It has never occurred: no winner in the computed table uses four classes. *The δ ≤ 1/16 tail is **39 rows over [6, 10⁶]**, beginning n = 527, 1175, 2075, 2183, 2279, 2303, 2507, 2639, 2747, 2759; it remains a table output and moves with any extension, and `check_doc_figures.py --pass scope` reports the current list, and a sentence naming members is stale the moment the frontier advances.* The branch-and-bound of §5 adds a little: it examined every n ≤ 10⁶ whose lower bound fell below the running floor, and none of them wanted a fourth class either.

**Open Problem 8(b)** lives where the three-class family is the best available. With the above-1/9 route refuted, the only path is the direct one — *but only below 1/25*: Theorem E.5 of `enumeration-proof.md` caps every fallback configuration at C(n,2)/25 (twelve small exceptions), which closes this item by theorem wherever δ > 1/25, i.e. throughout the computed range. It also **gets harder as the density floor falls**, since s < 1/√δ − 1: at the ladder's verified floor over 10⁶ the cap is s ≤ 3.65, so s = 4 and s = 5 are out of reach there and E.4's collapse of s = 3 to a single dead pair is the whole remaining content. That the branches with no theorem are unreachable is a **consequence of the current floor and expires with it** — recompute the cap rather than carrying the conclusion forward.

**The §4 barrier at exponent 3/2** is untouched: both engines give density Θ(1) where they apply, and the barrier concerns lower bounds on the least prime in an arithmetic progression. The two obstructions are independent.

---

## 8. Open questions specific to this document

1. **Extend the ladder past 10⁶.** The scan is complete below 10⁶ (§5) and gives δ ≥ 175813/3804661 = 0.046209898… at n = 2759, with nothing below 1/25 anywhere in range. Pushing further is O(N²/log N) — 78 minutes to 10⁶ (§5), so 10⁷ is on the order of days. The block minima rise overall (not monotonically block to block, §5) and the global minimum has been fixed since n = 20,000, so the expected return is confirmation rather than a new minimum. *Computing B(n) at the lowest worklist entries is no longer needed*: the exact table is complete to 10⁵ and agrees with the ladder, pinning the minimum at n = 2759 exactly.

2. **Bound the s = 4 and s = 5 branches.** The only item here that is a gap in a *proof* rather than in evidence — and it is now the *whole* of that gap, since Part E‴ closed the s = 2 leftover case that used to sit beside it. Note that these branches are unreachable above δ = 1/25 (the s-ladder) and the fallback branch as a whole is capped below it (Theorem E.5), so the two statements meet at one constant: **what is owed is the regime δ ≤ 1/25 and nothing else.** *Recounted:* n = 3059 and 3239 now score 0.083906 and 0.055155, so no computed n lies below 1/25 and the branch is empty in range; what is owed is purely theorem-side. E.1 caps s = 1 by the Mersenne constants and E.3(iii) caps the s = 2 repunit branch; s = 4 has neither, and is not thin enough for an E.4-style collapse. An absolute cap would have to come from the foreign block's twist, as in those two. The search clears it at every computed n, so nothing is unproved — but the gap widens as the floor falls.

3. **Predict the 1/12 shortfall from the singular series.** The odd/even split is **11.7% of odd (49,183 of 421,284) and one single even value (of 499,981)** below 1/12, over [6, 10⁶] — at the 2,600 frontier it was 6.7% and 0.08%, and 10.0% at 159,027, so the odd shortfall keeps *growing* with the range while the even one has vanished, which is itself the prediction to test: even n have the 1/4 class with a two-part shape always in supply, odd n pay the fusion count. Both engines' availability is computable heuristically, so this compares the whole framework of this document against measurement rather than testing any single family.

4. **Is the four-class family ever optimal?** Equivalently, does the triple coincidence of §6 ever occur? *Partial answer, measured.* Over odd n in [2×10⁵, 2.012×10⁵], the necessary condition — both the two- and three-class families below the four-class cap of 1/16 — holds at **95 of 600 values**, so it is far from rare. But at every one of those the three-class family still reaches 0.046–0.050, and a four-class family would have to beat that while capped at 1/16 = 0.0625 and needing **four** simultaneous prime conditions rather than three. The margin is a factor of only 1.25–1.35, against a supply penalty of one more log. So the answer is very likely no, and the reason is a squeeze rather than an obstruction — which also means it will not yield to a local-solubility argument. A proper heuristic estimate would compare the four-condition singular series against that margin directly; the machinery for it is `count_check.py` with a fourth form.

5. ~~**Do the ℓ = 3 escapes behave as the sparsity heuristic says?**~~ **Resolved (§4.3), and now proved rather than assumed.** All four escape routes reach **O(n/log n)** values of n: the residue's own ceiling confines the block to a ratio range of width under 4, which admits O(1) block sizes, leaving one prime's worth of freedom. Measured, the 2-power route's effectiveness falls 3.73% → 2.20% → 1.20% across n ≈ 10⁴, 10⁵, 10⁶ and the 3-power route reaches zero by 10⁶. The asymptotic constants are untouched; the escapes are conspicuous at computed sizes only because a log vanishes slowly.

6. **When does the single fused class lose to a split?** Over [6, 10⁶], S2 wins at 124,502 values and loses to a two-part configuration at the rest; the natural predictor is the cofactor F = n/Q(n), since S2 is worth ≈ 1/F and a split near the class ceiling is worth δ₀ ≈ 0.07–0.25. The distribution of n/Q(n) over the integers is classical, so predicting the S2 win count from it is a clean test. *(The earlier form of this item sliced by ω(n) = 2 — over [6, 10⁶], 124,495 one-part winners against 164,231 split among the 288,726 values with ω(n) = 2 — which was the pre-entangled reading of when a fused class exists; seven S2 winners have ω(n) = 3, and 98,870 ω(n) = 2 values have cofactor above 25, so the slice is the wrong one. Slice by n/Q(n).)*

7. **Efficiency below 1.** The distribution of the largest prime-power divisor of r − 1 over primes r is a shifted-prime question of Erdős type; the known results should be imported rather than re-derived, since η is what fixes every constant in §3.3.
