"""m(p) for graph properties on n vertices: the iso-level value of every p-group's congruence, which by the
reduction in rv-mismatched-endpoints.md §3a depends only on p. Computed from a Sylow p-subgroup P of S_n
(blocks from the base-p digits of n): the number of P-fixed graphs in an iso class is ≡ its size (mod p).
m(p) is the least E such that 1 plus some signed class counts (classes with ≤ E edges) is 0 mod p.
Usage: nm_mp.py N_MIN N_MAX [EMAX_FACTOR=3]   (EMAX = factor * n)"""
import sys, itertools
import pynauty
from nm_ladder import sylow_block_gens, edge_orbits, primes_upto
def sylow_gens(n, p):
    digits, m = [], n
    while m: digits.append(m % p); m //= p
    gens, base = [], 0
    for k in range(len(digits) - 1, 0, -1):
        for _ in range(digits[k]):
            for g in sylow_block_gens(base, p, k):
                full = list(range(n))
                for a, b in g.items(): full[a] = b
                gens.append(tuple(full))
            base += p ** k
    return gens
def m_of(n, p, EMAX):
    gens = sylow_gens(n, p)
    if not gens: return 1, []
    orbs, Ee, _ = edge_orbits(n, gens)
    orbs = sorted(orbs, key=len)
    def cert(es):
        adj = {v: [] for v in range(n)}
        for a, b in es: adj[a].append(b); adj[b].append(a)
        return pynauty.certificate(pynauty.Graph(n, adjacency_dict=adj))
    reach = {1 % p}
    sizes = sorted({len(o) for o in orbs})
    for E in range(1, EMAX + 1):
        cnt = {}
        def rec(i, es, sz):
            if sz == E:
                c = cert(es); cnt[c] = cnt.get(c, 0) + (-1 if E % 2 else 1); return
            for j in range(i, len(orbs)):
                if sz + len(orbs[j]) > E: break
                rec(j + 1, es + [Ee[k] for k in orbs[j]], sz + len(orbs[j]))
        rec(0, [], 0)
        for r in cnt.values(): reach |= {(x + r) % p for x in reach}
        if 0 in reach: return E, sizes[:4]
    return None, sizes[:4]
a, b = int(sys.argv[1]), int(sys.argv[2]); fac = float(sys.argv[3]) if len(sys.argv) > 3 else 3
for n in range(a, b + 1):
    res = {}
    for p in primes_upto(n):
        v, s = m_of(n, p, int(fac * n))
        res[p] = v
    vals = [v for v in res.values() if v is not None]
    forced = [p for p, v in res.items() if v is None]
    best = max(vals) if vals else None
    arg = [p for p, v in res.items() if v == best]
    print(f"n={n} mu_iso={'C(n,2) (forced by p=%s)' % forced if forced else best} argmax p={arg} "
          + " ".join(f"m({p})={'—' if v is None else v}" for p, v in res.items() if v is None or v > 2), flush=True)
