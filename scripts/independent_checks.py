#!/usr/bin/env python3
"""Independent recomputations from the session-20 audit.

Each check recomputes a figure quoted in the notes from first principles, with
code that shares nothing with the script that first produced it, and asserts the
quoted value.  Standard library only; well under a second.

    python3 independent_checks.py           # everything
    python3 independent_checks.py --fast    # skip the slow products

A failure means either the note or this script is wrong; the assertion message
names the note and the figure.
"""
import math, sys
from fractions import Fraction

FAST = "--fast" in sys.argv
ok = 0


def check(cond, what):
    global ok
    if not cond:
        raise AssertionError(what)
    ok += 1
    print(f"  ok  {what}")


def primes_upto(n):
    s = bytearray([1]) * (n + 1); s[0:2] = b"\0\0"
    for i in range(2, int(n ** .5) + 1):
        if s[i]:
            s[i * i::i] = bytearray(len(s[i * i::i]))
    return [i for i in range(n + 1) if s[i]]


def is_prime(n):
    if n < 2: return False
    for p in (2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31, 37):
        if n % p == 0: return n == p
    d, s = n - 1, 0
    while d % 2 == 0: d //= 2; s += 1
    for a in (2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31, 37):
        x = pow(a, d, n)
        if x in (1, n - 1): continue
        for _ in range(s - 1):
            x = x * x % n
            if x == n - 1: break
        else:
            return False
    return True


def cap(F, eta):
    return eta / (1 + math.sqrt(F * eta)) ** 2


# ----------------------------------------------------------------------------
print("threshold-beyond-mu.md §3: which k qualify (C_k-invariant proper complexes)")


def cyclic_chis(k):
    full = (1 << k) - 1
    rot = lambda m: ((m << 1) | (m >> (k - 1))) & full
    orbs, seen = [], set()
    for m in range(1, full):
        if m in seen: continue
        o, x = [], m
        while x not in o: o.append(x); x = rot(x)
        seen.update(o); orbs.append(o)
    orbs.sort(key=lambda o: bin(o[0]).count("1"))
    idx = {x: i for i, o in enumerate(orbs) for x in o}
    count, vals = 0, set()

    def dfs(i, chosen, chi):
        nonlocal count
        if i == len(orbs):
            count += 1; vals.add(chi); return
        dfs(i + 1, chosen, chi)
        m = orbs[i][0]
        bits = [j for j in range(k) if m >> j & 1]
        if len(bits) == 1 or all(idx[m & ~(1 << j)] in chosen for j in bits):
            chosen.add(i)
            dfs(i + 1, chosen, chi + len(orbs[i]) * (-1) ** (len(bits) - 1))
            chosen.discard(i)
    dfs(0, set(), 0)
    return count, sorted(vals)


TABLE = {2: (2, [0, 2]), 3: (3, [0, 3]), 4: (6, [-2, 0, 2, 4]), 5: (9, [-5, 0, 5]),
         6: (42, [-9, -7, -6, -4, -3, -1, 0, 2, 3, 5, 6, 8, 9, 11]),
         7: (99, [-14, -7, 0, 7, 14, 21])}
QCOL = {2: [], 3: [2], 4: [3], 5: [2, 3], 6: [2, 5, 7], 7: [2, 3, 5, 13]}
for k, want in TABLE.items():
    got = cyclic_chis(k)
    check(got == want, f"k = {k}: {want[0]} complexes, χ ∈ {want[1]}")
    qs = sorted(q for q in primes_upto(64) if any((c - 1) % q == 0 for c in got[1]))
    check(qs == QCOL[k], f"k = {k}: q with some χ ≡ 1 (mod q) = {QCOL[k]}")

# ----------------------------------------------------------------------------
print("shape-counting.md §1: N(δ₀), N_foreign and the strict counts")


def shape_count(L, strict=False):
    tot = mult = 0

    def rec(minF, budget, m1, nonempty):
        nonlocal tot, mult
        if nonempty: tot += m1 + 1; mult += 1
        F = minF
        while True:
            c = math.sqrt(F)
            if (c >= budget - 1e-12) if strict else (c > budget + 1e-12): break
            rec(F, budget - c, m1 + (F == 1), True); F += 1
    rec(1, L, 0, False)
    return tot, tot - mult


FLOOR = Fraction(175813, 3804661)
for d0, N, Nf, Ns in [(Fraction(1, 9), 24, 9, 17), (Fraction(1, 16), 65, 25, 53),
                      (0.051813, 83, 30, None), (FLOOR, 112, 42, None),
                      (Fraction(1, 25), 164, 66, 145)]:
    L = 1 / math.sqrt(float(d0))
    check(shape_count(L) == (N, Nf), f"δ₀ = {float(d0):.6f}: N = {N}, N_foreign = {Nf}")
    if Ns is not None:
        check(shape_count(L, True)[0] == Ns, f"δ₀ = {float(d0):.6f}: strict N = {Ns}")

# ----------------------------------------------------------------------------
print("fusion bound and system counts above 1/25")
FMAX = max(F for F in range(1, 40) if (1 + math.sqrt(F)) ** 2 < 25 - 1e-12)
check(FMAX == 15 and abs(cap(16, 1) - 1 / 25) < 1e-15, "cap_16(1) = 1/25 exactly, so F ≤ 15")
check(len(range(2, 16, 2)) + 5 == 12 and len(range(1, 16, 2)) + 5 == 13,
      "12 systems at odd n, 13 at even n")

# ----------------------------------------------------------------------------
print("ceiling and cap constants (aod §3.3.5, directed §3, three-uniform §5.7)")
for (F, eta), v in {(1, 1): .25, (1, 1/3): (2 - 3 ** .5) / 2, (2, 1): 3 - 2 * 2 ** .5,
                    (2, .5): 1 / 8, (2, 1/3): 5 - 2 * 6 ** .5, (4, 1/3): 7 - 4 * 3 ** .5,
                    (2, 1/6): (2 - 3 ** .5) / 4, (6, .5): (2 - 3 ** .5) / 4,
                    (3, .5): 5 - 2 * 6 ** .5, (4, 1/6): (5 - 2 * 6 ** .5) / 2,
                    (2, 1/12): (7 - 2 * 6 ** .5) / 50, (4, 1): 1 / 9}.items():
    check(abs(cap(F, eta) - v) < 1e-12, f"cap_{F}({eta:.4g}) = {v:.6f}")
check(26 ** 2 == 676 and 15 ** 2 * 3 == 675, "class 11: 7 − 4√3 > (2 − √3)/4 rests on 676 > 675")
for F, eta in [(1, 1), (1, 1/3), (2, 1), (2, .5), (2, 1/3), (4, 1/3)]:
    b3 = 1 / (math.sqrt(2 * F) + math.sqrt(2 / eta)) ** 2
    check(abs(b3 - cap(F, eta) / 2) < 1e-12, f"k = 3: β₃ = cap_{F}({eta:.4g})/2")

# ----------------------------------------------------------------------------
print("domination thresholds at the ladder floor (a18 §3, t5 §3)")
fl = float(FLOOR)


def thr(X):
    n = 6
    while not fl * n * (n - 1) / 2 > X(n): n += 1
    return n


check(thr(lambda n: n ** 1.5 / 2) == 471, "fused-outside: n ≥ 471")
check(thr(lambda n: n * math.log2(n)) == 371, "sharing: n ≥ 371")
check(FLOOR == Fraction(175813, 2759 * 2758 // 2), "floor = 175813/C(2759,2)")

# ----------------------------------------------------------------------------
print("arithmetic facts quoted in ladder-completeness, burnside-ring-view, mu-theta-n2-note")
check([e for e in range(1, 13) if is_prime(2 * 3 ** e + 1) and is_prime(4 * 3 ** e + 1)] == [1, 2, 6],
      "(2·3^e+1, 4·3^e+1) both prime at e = 1, 2, 6 only (e ≤ 12)")
check(1459 + 2917 == 4376 and is_prime(1459) and is_prime(2917), "the S6 pair (1459, 2917) at n = 4376")
P5000 = primes_upto(5000)
check(sum(1 for p in P5000 if p % 4 == 3) == 339, "339 primes ≡ 3 (mod 4) below 5000")
check(len(P5000) - 2 == 667, "667 primes in [5, 5000)")
check([p for p in P5000 if p % 4 == 3 and p < 127] ==
      [3, 7, 11, 19, 23, 31, 43, 47, 59, 67, 71, 79, 83, 103, 107], "p ≡ 3 (mod 4) below 127")
chi = 45856441
check(math.gcd(chi - 1, math.factorial(10)) == 2520 and math.factorial(10) // 2520 == 1440,
      "n = 10 candidate: gcd(χ − 1, 10!) = 2520, quotient 1440")
# mu-theta-n2-note §2 admissible-d table, from the mod-4 and mod-3 rules
ADM = {0: "all", 1: [2], 2: [6, 12], 3: [4, 12], 4: [2, 4], 5: [6], 6: "all", 7: [4],
       8: [6, 12], 9: [2, 6], 10: [2, 4], 11: [12]}
for c, want in ADM.items():
    got = [d for d in (2, 4, 6, 12)
           if not (c % 2 == 1 and ((d % 4 == 2) != (c % 4 == 1)))
           and not (c % 3 == 2 and d in (2, 4)) and not (c % 3 == 1 and d in (6, 12))]
    check(got == ([2, 4, 6, 12] if want == "all" else want), f"n ≡ {c} (mod 12): admissible d = {want}")

# ----------------------------------------------------------------------------
print("cyclotomic and Johnson orders (johnson-presentations §5a)")
for n, c, F in [(21, 7, 3), (55, 11, 5), (39, 13, 3)]:
    check(c * c * (c - 1) < c ** F * F * (c - 1),
          f"n = {n}: Reed–Solomon order {c*c*(c-1)} against witness {c**F*F*(c-1)}")

# ----------------------------------------------------------------------------
if not FAST:
    print("singular-series products (mu-theta-n2-note §2, bcp-to-floor §9b)")
    P = primes_upto(2 * 10 ** 6)[2:]
    C0 = math.prod((1 - 3 / l) / (1 - 1 / l) ** 3 for l in P)
    check(abs(C0 - 0.635166) < 1e-6, f"C₀ = {C0:.6f}")
    check(abs(4 * 9 / 8 * C0 - 2.858249) < 1e-5, f"S(n, d) ≥ {4*9/8*C0:.6f}")
    pr = math.prod(1 - 2 / ((l - 1) * (l - 2)) for l in P)
    check(abs(pr - 0.7216) < 5e-5, f"∏_{{ℓ≥5}}(1 − 2/((ℓ−1)(ℓ−2))) = {pr:.4f}")

print(f"\n{ok} checks passed.")
