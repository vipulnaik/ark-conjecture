#!/usr/bin/env python3
"""linear_mu.py -- the mu* analogue for linear ARK at k = 2 (notes/linear-ark.md).
mu*_lin(n, q, k) = max over subgroups H of GL(n,q) with a normal p-subgroup and cyclic quotient of the smallest
H-orbit on k-dimensional subspaces. A nontrivial monotone invariant property all of whose members are smaller is
evasive (Oliver, as for mu*). Coordinates: N = [n choose k]_q.
  part A: n = 4, q = 2, exact. Every p-subgroup is conjugate into the chosen Sylow subgroups (2: unitriangular, order
          64, all its subgroups; 3: order 9, all its subgroups; 5, 7: cyclic), and every such H is P<g>, g in N(P).
  part B: q = 2, n = 3..NMAX, the family inside GammaL(1, 2^n) = Singer x| Frobenius: H = <Sylow-r of the Singer
          cycle, g> for every prime r | 2^n - 1 and every g, plus cyclic <g>. A lower bound for mu*_lin.
  part C: k = 3, n = 6, 7, the same GammaL(1) family (k-subspaces as sets of their nonzero vectors). By duality
          k and n - k give equivalent actions, so k = 3 is new only from n = 6.
usage: python3 linear_mu.py [NMAX]   (NMAX default 9)"""
import sys, itertools, math, numpy as np
NMAX = int(sys.argv[1]) if len(sys.argv) > 1 else 9
def orbit_sizes(perms, N):            # perms: list of int arrays on range(N); returns sorted orbit sizes
    lab = np.arange(N)
    while True:
        new = lab.copy()
        for p in perms: np.minimum.at(new, p, new[np.arange(N)]); new = np.minimum(new, new[p])
        if (new == lab).all(): break
        lab = new
    return sorted(np.unique(lab, return_counts=True)[1].tolist())
# ---------------- part A: GL(4,2) exactly
def gl_elements(n):
    out = []
    for cols in itertools.product(range(1, 1 << n), repeat=n):
        span = {0}
        for c in cols: span |= {s ^ c for s in span}
        if len(span) == 1 << n:
            row = []
            for v in range(1 << n):
                r = 0
                for i in range(n):
                    if v >> i & 1: r ^= cols[i]
                row.append(r)
            out.append(row)
    return np.array(out, dtype=np.int64)
G = gl_elements(4); NG = len(G); assert NG == 20160
W = 16 ** np.arange(16, dtype=np.int64)
key = lambda A: (A[..., 1:] * W[1:]).sum(-1)
keys = key(G); kidx = {int(k): i for i, k in enumerate(keys)}
Ginv = np.argsort(G, axis=1)
lines = sorted({frozenset((a, b, a ^ b)) for a in range(1, 16) for b in range(1, 16) if a != b}); L = {l: i for i, l in enumerate(lines)}
lperm = np.array([[L[frozenset(int(G[g][v]) for v in l)] for l in lines] for g in range(NG)], dtype=np.int64)
def mulidx(a, b): return kidx[int(key(G[a][G[b]]))]        # a o b
I = kidx[int(key(np.arange(16)))]
def close(gens):
    S = {I}; fr = [I]
    while fr:
        nf = []
        for s in fr:
            for g in gens:
                t = mulidx(g, s)
                if t not in S: S.add(t); nf.append(t)
        fr = nf
    return frozenset(S)
def order(g):
    k, h = 1, g
    while h != I: h = mulidx(g, h); k += 1
    return k
U = [i for i in range(NG) if all((int(G[i][1 << j]) ^ (1 << j)) < (1 << j) for j in range(4))]; assert len(U) == 64
def all_subgroups(S):
    subs = {frozenset([I])}; fr = list(subs)
    while fr:
        nf = []
        for H in fr:
            for g in S:
                if g not in H:
                    K = close(list(H) + [g])
                    if K not in subs: subs.add(K); nf.append(K)
        fr = nf
    return subs
o3 = next(g for g in range(NG) if order(g) == 3)
S3 = next(close([o3, h]) for h in range(NG) if order(h) == 3 and mulidx(o3, h) == mulidx(h, o3) and h not in close([o3]))
Ps = all_subgroups(U) | all_subgroups(list(S3)) | {close([next(g for g in range(NG) if order(g) == p)]) for p in (5, 7)}
print(f"# part A: GL(4,2), {len(Ps)} p-subgroups (all of a Sylow 2 and Sylow 3, cyclic 5 and 7)", flush=True)
best = (0,)
for P in Ps:
    gens = []; cur = frozenset([I])
    for h in sorted(P):
        if h not in cur: gens.append(h); cur = close(gens)
    ok = np.ones(NG, dtype=bool)
    Pk = np.array([keys[i] for i in P])
    for x in gens:                                         # g x g^-1 in P, for all g at once
        conj = np.take_along_axis(G, G[x][Ginv], axis=1)
        ok &= np.isin(key(conj), Pk)
    for g in np.nonzero(ok)[0]:
        o = orbit_sizes([lperm[h] for h in gens + [int(g)]], 35)
        if o[0] > best[0]: best = (o[0], o, len(P))
print(f"mu*_lin(4,2,2) = {best[0]} of N = 35 (orbit sizes {best[1]}, |P| = {best[2]}); "
      f"log mu*/log N = {math.log(best[0]) / math.log(35):.3f}", flush=True)
# ---------------- part B: GammaL(1, 2^n)
def gf_mul_table(n, poly):
    def mul(a, b):
        r = 0
        while b:
            if b & 1: r ^= a
            b >>= 1; a <<= 1
            if a >> n & 1: a ^= poly
        return r
    return mul
PRIM = {3: 0b1011, 4: 0b10011, 5: 0b100101, 6: 0b1000011, 7: 0b10000011, 8: 0b100011101, 9: 0b1000010001}
def factor(m):
    f = {}; d = 2
    while d * d <= m:
        while m % d == 0: f[d] = f.get(d, 0) + 1; m //= d
        d += 1
    if m > 1: f[m] = f.get(m, 0) + 1
    return f
print("\n# part B: H inside GammaL(1, 2^n): Sylow-r of the Singer cycle (or trivial) extended by any g", flush=True)
print("n  N(lines)  m=2^n-1  best min orbit  log/log  transitive  best H")
def family(n, k):
    mul = gf_mul_table(n, PRIM[n]); m = (1 << n) - 1
    w = 2; pw = [1]
    for _ in range(m - 1): pw.append(mul(pw[-1], w))
    assert len(set(pw)) == m                               # w = x is primitive
    lg = {v: i for i, v in enumerate(pw)}
    def span(vs):
        S = {0}
        for v in vs: S |= {s ^ v for s in S}
        return S
    ls = set()
    for vs in itertools.combinations(range(1, m + 1), k):
        S = span(vs)
        if len(S) == 1 << k: ls.add(tuple(sorted(S - {0})))
    ls = sorted(ls)
    LI = {l: i for i, l in enumerate(ls)}; N = len(ls)
    arr = np.array(ls, dtype=np.int64)
    def perm_of(e, f):                                     # x -> w^e * x^(2^f)
        tab = np.zeros(m + 1, dtype=np.int64)
        for v in range(1, m + 1): tab[v] = pw[(e + lg[v] * (1 << f)) % m]
        im = np.sort(tab[arr], axis=1)
        return np.array([LI[tuple(r)] for r in im.tolist()], dtype=np.int64)
    cache = {}
    def P_(e, f):
        if (e, f) not in cache: cache[(e, f)] = perm_of(e, f)
        return cache[(e, f)]
    bestB = (0,)
    for r, a in [(1, 0)] + sorted(factor(m).items()):
        sy = [] if r == 1 else [P_((m // r ** a) % m, 0)]  # Sylow-r of the Singer cycle (cyclic)
        for f in range(n):
            for e in range(m):
                o = orbit_sizes(sy + [P_(e, f)], N)
                if o[0] > bestB[0]: bestB = (o[0], o, f"Sylow-{r}^{a} with w^{e}.Frob^{f}" if r > 1 else f"<w^{e}.Frob^{f}>")
    print(f"{n}  k={k}  {N:8d}  {m:7d}  {bestB[0]:14d}  {math.log(bestB[0]) / math.log(N):7.3f}  {str(bestB[0] == N):10s}  {bestB[2]}", flush=True)
for n in range(3, NMAX + 1): family(n, 2)
print("\n# part C: k = 3")
for n in (6, 7): family(n, 3)
