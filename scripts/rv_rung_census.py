"""Census of the nm rungs at a small transitive group: among all G-invariant f with f(empty)=1, f(X)=0,
how many pass each rung in turn, and how many are non-evasive. Rungs: (1) every cyclic p-subgroup's
congruence (CR); (2) + exact balance; (3) + balance on both halves along point 0 (first query);
(4) non-evasive (exact depth < N by DP over subcubes). Usage: rv_rung_census.py A4 | S4 (degree 6)"""
import sys, itertools
from functools import lru_cache
E6 = list(itertools.combinations(range(4), 2)); N = 6
def edge_perm(v):
    return tuple(E6.index(tuple(sorted((v[a], v[b])))) for a, b in E6)
def closure(gens):
    G = {tuple(range(N))}; fr = list(G)
    while fr:
        nf = []
        for h in fr:
            for g in gens:
                c = tuple(g[h[i]] for i in range(N))
                if c not in G: G.add(c); nf.append(c)
        fr = nf
    return G
vg = {"A4": [(1, 2, 0, 3), (1, 0, 3, 2)], "S4": [(1, 0, 2, 3), (1, 2, 3, 0)]}[sys.argv[1]]
G = closure([edge_perm(v) for v in vg])
def img(g, m): return sum(1 << g[i] for i in range(N) if m >> i & 1)
cls = {}
for m in range(1 << N): cls.setdefault(min(img(g, m) for g in G), []).append(m)
keys = sorted(cls); cid = {m: keys.index(k) for k in keys for m in cls[k]}
free = [i for i, k in enumerate(keys) if k not in (0, (1 << N) - 1)]
def order(g):
    h, k = g, 1
    while h != tuple(range(N)): h = tuple(g[h[i]] for i in range(N)); k += 1
    return k
cyc = []
for g in G:
    o = order(g)
    if o > 1 and all(o % q for q in range(2, o) if o % q == 0 and all(q % r for r in range(2, q))) or o in (2, 3, 4, 5, 7, 8, 9):
        ps = [q for q in (2, 3, 5, 7) if o % q == 0]
        if len(ps) == 1: cyc.append((g, ps[0]))
fix = [(p, [m for m in range(1 << N) if img(g, m) == m]) for g, p in cyc]
sgn = lambda m: -1 if bin(m).count("1") % 2 else 1
def subcubes():
    for spec in itertools.product((0, 1, 2), repeat=N):
        yield spec
def members(spec):
    base = sum(1 << i for i in range(N) if spec[i] == 1); fr = [i for i in range(N) if spec[i] == 2]
    for bits in itertools.product((0, 1), repeat=len(fr)):
        yield base | sum(1 << fr[j] for j in range(len(fr)) if bits[j])
specs = [s for s in subcubes() if 2 in s]
memb = {s: list(members(s)) for s in specs}
counts = [0] * 5
for bits in itertools.product((0, 1), repeat=len(free)):
    val = [0] * len(keys); val[cid[0]] = 1
    for i, b in zip(free, bits): val[i] = b
    f = lambda m: val[cid[m]]
    counts[0] += 1
    if any(sum(sgn(m) * f(m) for m in F) % p for p, F in fix): continue
    counts[1] += 1
    if sum(sgn(m) * f(m) for m in range(1 << N)): continue
    counts[2] += 1
    if any(sum(sgn(m) * f(m) for m in range(1 << N) if (m & 1) == b) for b in (0, 1)): continue
    counts[3] += 1
    @lru_cache(None)
    def D(spec):
        if 2 not in spec: return 0
        ms = memb[spec]; v = f(ms[0])
        if all(f(m) == v for m in ms): return 0
        return 1 + min(max(D(spec[:i] + (b,) + spec[i+1:]) for b in (0, 1)) for i in range(N) if spec[i] == 2)
    if D((2,) * N) < N: counts[4] += 1
names = ["all mismatched G-invariant f", "pass every cyclic p-congruence (CR)", "+ exact balance", "+ balance on both halves at point 0", "non-evasive"]
print(sys.argv[1], "on the 6 edges of K4:", len(keys), "classes")
for n_, c in zip(names, counts): print(f"  {c:6d}  {n_}")
