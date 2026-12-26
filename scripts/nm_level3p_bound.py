"""The bound m(p) <= 3p for n = kp or kp + 1 (1 <= k < p, p odd): with the level-p class (+k/2), A circulant
classes at level 2p (-k/2 each) and B circulant classes at level 3p (+k/2 each), the sums 1 + t k/2 cover every
t in [-A, B + 1], so 0 is reached whenever -2/k (mod p) has a representative there; always once A + B + 2 >= p.
A = full rotation orbits of 2-subsets of Z/q, B = of 3-subsets, q = (p - 1)/2. Checks every k < p for p < PMAX
and reports the cases where the window misses (then the bound needs other classes). Usage: nm_level3p_bound.py PMAX"""
import sys
from math import comb
PMAX = int(sys.argv[1])
def full_orbits(q, r):
    # rotation orbits of r-subsets of Z/q of full size q (Burnside on the periodic ones)
    per = 0
    for d in range(1, q):
        if q % d == 0 and r % (q // d) == 0:
            pass
    # count subsets with nontrivial period by inclusion: a subset is periodic iff fixed by rotation by q/m, m > 1
    from itertools import combinations
    full = sum(1 for S in combinations(range(q), r)
               if all(tuple(sorted((x + s) % q for x in S)) != S for s in range(1, q)))
    return full // q
miss = []
for p in range(3, PMAX):
    if any(p % d == 0 for d in range(2, p)): continue
    q = (p - 1) // 2
    A, B = full_orbits(q, 2), full_orbits(q, 3)
    for k in range(1, p):
        t0 = (-2 * pow(k, p - 2, p)) % p
        if not any((t0 - t) % p == 0 for t in range(-A, B + 2)):
            miss.append((p, k, A, B))
    if A + B + 2 >= p: print(f"p={p}: A={A} B={B}, window covers Z/p: m(p) <= 3p for every k < p")
print("misses (p, k, A, B):", miss)
