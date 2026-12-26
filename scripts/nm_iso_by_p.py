"""Check of the reduction: at the iso level, a p-group H's congruence is Σ_X (−1)^{e(X)} |X| f(X) ≡ 0 (mod p)
over iso classes X, for every p-group H (the number of H-fixed members of an S_n-orbit X is ≡ |X| mod p).
So m_iso(H) depends only on p. This computes m(p) = least E such that 1 + Σ over a set of classes with
<= E edges (other than the empty graph) of (−1)^e |X| can be 0 mod p. Usage: nm_iso_by_p.py n EMAX"""
import sys, itertools, math
import pynauty
n, EMAX = int(sys.argv[1]), int(sys.argv[2])
pairs = list(itertools.combinations(range(n), 2))
def g_of(es):
    adj = {v: [] for v in range(n)}
    for a, b in es: adj[a].append(b); adj[b].append(a)
    return pynauty.Graph(n, adjacency_dict=adj)
layer = {pynauty.certificate(g_of([])): []}
levels = []
for k in range(1, EMAX + 1):
    nl = {}
    for es in layer.values():
        for e in pairs:
            if e in es: continue
            es2 = es + [e]; c = pynauty.certificate(g_of(es2))
            if c not in nl: nl[c] = es2
    size = [math.factorial(n) // round(pynauty.autgrp(g_of(es))[1] * 10 ** pynauty.autgrp(g_of(es))[2]) for es in nl.values()]
    levels.append(size); layer = nl
primes = [p for p in range(2, n * (n - 1) // 2 + 1) if all(p % d for d in range(2, p))]
out = {}
for p in primes:
    reach = {1 % p}; val = None
    for k, sizes in enumerate(levels, 1):
        for s in sizes:
            r = (-1) ** k * s
            reach |= {(x + r) % p for x in reach}
        if 0 in reach: val = k; break
    out[p] = val if val else f">{EMAX}"
print(f"n={n}:", " ".join(f"m({p})={v}" for p, v in out.items() if p <= n + 2 or v != 1))
