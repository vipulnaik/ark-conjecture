"""m(p) for directed graph properties (S_n on the n(n-1) arcs), from a Sylow p-subgroup of S_n, as nm_mp.py does
for graphs: the class-size lemma holds for any G-set, so the iso-level congruence again depends only on p.
m(p) = least E such that 1 plus some signed class counts of P-fixed digraphs with <= E arcs is 0 mod p.
Prints mu_iso_dir(n) = max_p m(p), with the prediction Q_dir(n) = largest prime power dividing n or n - 1.
Usage: nm_mp_dir.py N_MIN N_MAX [EMAX_FACTOR]"""
import sys, itertools
import pynauty
from nm_ladder import primes_upto, sylow_block_gens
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

def arc_orbits(n, gens):
    arcs = list(itertools.permutations(range(n), 2)); idx = {a: i for i, a in enumerate(arcs)}
    par = list(range(len(arcs)))
    def find(x):
        while par[x] != x: par[x] = par[par[x]]; x = par[x]
        return x
    for g in gens:
        for i, (a, b) in enumerate(arcs):
            j = idx[(g[a], g[b])]; ri, rj = find(i), find(j)
            if ri != rj: par[ri] = rj
    orb = {}
    for i in range(len(arcs)): orb.setdefault(find(i), []).append(i)
    return list(orb.values()), arcs
def m_of(n, p, EMAX):
    gens = sylow_gens(n, p)
    if not gens: return 1
    orbs, arcs = arc_orbits(n, gens); orbs.sort(key=len)
    def cert(es):
        adj = {v: [] for v in range(n)}
        for a, b in es: adj[a].append(b)
        return pynauty.certificate(pynauty.Graph(n, directed=True, adjacency_dict=adj))
    reach = {1 % p}
    for E in range(1, EMAX + 1):
        cnt = {}
        def rec(i, es, sz):
            if sz == E:
                c = cert(es); cnt[c] = cnt.get(c, 0) + (-1 if E % 2 else 1); return
            for j in range(i, len(orbs)):
                if sz + len(orbs[j]) > E: break
                rec(j + 1, es + [arcs[k] for k in orbs[j]], sz + len(orbs[j]))
        rec(0, [], 0)
        for r in cnt.values(): reach |= {(x + r) % p for x in reach}
        if 0 in reach: return E
    return None
def Qdir(n):
    best = 1
    for m in (n, n - 1):
        for p in primes_upto(m):
            q = 1
            while m % (q * p) == 0: q *= p
            best = max(best, q)
    return best
a, b = int(sys.argv[1]), int(sys.argv[2]); fac = float(sys.argv[3]) if len(sys.argv) > 3 else 2.5
for n in range(a, b + 1):
    res = {p: m_of(n, p, int(fac * n)) for p in primes_upto(n)}
    forced = [p for p, v in res.items() if v is None]
    best = max(v for v in res.values() if v is not None)
    print(f"n={n} mu_iso_dir={'forced by %s' % forced if forced else best} Q_dir={Qdir(n)} "
          + " ".join(f"m({p})={'—' if v is None else v}" for p, v in res.items() if v is None or v > 2), flush=True)
