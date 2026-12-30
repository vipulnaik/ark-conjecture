#!/usr/bin/env python3
"""relative_forcing.py -- forcing with the isolated-vertex frame fixed (oen 7.9, session log 115).

Properties P on n vertices that contain Iso_n (every graph with an isolated vertex) and whose spanning members have at
most B edges.  Unknowns: one 0/1 variable per isomorphism class (S_n-classes; A_n-classes with --chiral) of spanning graphs with at most B edges met below.
For each Oliver class H (oliver_class_list.g format, generators given), the H-invariant spanning graphs with at most B
edges are the spanning unions of H-orbitals of total size <= B; their signed sum must equal the deficit
d_H = 1 - chi(Iso^H) (iso_frame_deficits.py), exactly or mod each top prime.  Groups with more than CAP such unions are
skipped.  Down-closure among spanning classes: an embedding i -> j (literal containment of labelled copies, or
embw.c's step-capped search, maps checked) gives X_j => X_i.  Skipping groups and missing embeddings only weaken
the system, so INFEASIBLE means: no OCR property contains Iso_n with spanning members of at most B edges.  Feasible
proves nothing by itself; a solution is a candidate to check against every class and the global chi.
usage: python3 relative_forcing.py GROUPFILE N B [CAP] [--solution OUT.json] [--core] [--chiral]"""
import sys, json, itertools, collections, os, ctypes, subprocess, time
import pynauty
from ortools.sat.python import cp_model
import ortools_quiet  # noqa: F401  (stops OR-Tools' per-call deprecation flood; see the module)

GF, N, B = sys.argv[1], int(sys.argv[2]), int(sys.argv[3])
CAP = int(sys.argv[4]) if len(sys.argv) > 4 and not sys.argv[4].startswith('--') else 200000
OUT = sys.argv[sys.argv.index('--solution') + 1] if '--solution' in sys.argv else None
t0 = time.time()
X = list(itertools.combinations(range(N), 2)); idx = {x: i for i, x in enumerate(X)}; FULL = (1 << N) - 1

CHIRAL = '--chiral' in sys.argv
def perm_parity(p):
    seen = [False] * len(p); s = 0
    for i in range(len(p)):
        if not seen[i]:
            j = i; L = 0
            while not seen[j]: seen[j] = True; j = p[j]; L += 1
            s += L - 1
    return s % 2
def cert(edges):
    adj = {v: [] for v in range(N)}
    for a, b in edges: adj[a].append(b); adj[b].append(a)
    g = pynauty.Graph(N, adjacency_dict=adj); c = pynauty.certificate(g)
    if not CHIRAL: return c
    # A_n-classes: an S_n-class splits in two exactly when every automorphism is even; the hand is the parity of the
    # canonical labelling (two copies differ by c2^-1 c1, even iff the parities agree)
    gens = pynauty.autgrp(g)[0]
    if any(perm_parity(p) for p in gens): return (c, 0)
    return (c, 1 + perm_parity(pynauty.canon_label(g)))

groups = []
for line in open(GF):
    o, ex, qs, gl = line.strip().split('|')
    gens = [g + list(range(len(g), N)) for g in json.loads(gl)]
    par = list(range(N))
    def f(a):
        while par[a] != a: par[a] = par[par[a]]; a = par[a]
        return a
    for g in gens:
        for v in range(N): par[f(v)] = f(g[v])
    sizes = list(collections.Counter(f(v) for v in range(N)).values())
    chi = sum((1 if r % 2 else -1) for r in range(1, len(sizes) + 1) for S in itertools.combinations(sizes, r) if sum(S) <= N - 2)
    par = list(range(len(X)))
    for g in gens:
        for i, (a, b) in enumerate(X): par[f(i)] = f(idx[tuple(sorted((g[a], g[b])))])
    ob = collections.defaultdict(list)
    for i in range(len(X)): ob[f(i)].append(X[i])
    groups.append((int(o), ex == 'true', json.loads(qs), 1 - chi, list(ob.values())))

cls = {}; copies = []; nedge = []; conds = []; skipped = 0
for o, ex, qs, d, orbs in groups:
    sizes = [len(x) for x in orbs]
    dp = [0] * (B + 1); dp[0] = 1
    for s in sizes:
        for v in range(B, s - 1, -1): dp[v] += dp[v - s]
    if sum(dp) - 1 > CAP: skipped += 1; continue
    terms = collections.Counter()
    def rec(k, F, tot, cover):
        if k == len(orbs):
            if F and cover == FULL:
                edges = [e for i in F for e in orbs[i]]; c = cert(edges)
                if c not in cls:
                    cls[c] = len(copies); copies.append([]); nedge.append(len(edges))
                if len(copies[cls[c]]) < 30:
                    copies[cls[c]].append(sum(1 << idx[e] for e in edges))
                terms[cls[c]] += 1 if len(F) % 2 else -1
            return
        rec(k + 1, F, tot, cover)
        if tot + sizes[k] <= B:
            cov = cover
            for a, b in orbs[k]: cov |= (1 << a) | (1 << b)
            rec(k + 1, F + [k], tot + sizes[k], cov)
    rec(0, [], 0, 0)
    conds.append((o, ex, qs, d, dict(terms)))
K = len(copies)
print(f"n={N} B={B} CAP={CAP}: {len(conds)} groups used ({skipped} over CAP), {K} spanning classes ({time.time()-t0:.0f}s)", flush=True)

# embeddings among spanning classes
WD = (N + 63) // 64; LIB = f'/tmp/libembw{WD}.so'
if not os.path.exists(LIB):
    subprocess.check_call(['gcc', '-O2', '-shared', '-fPIC', f'-DW={WD}', '-o', LIB, os.path.join(os.path.dirname(os.path.abspath(__file__)), 'embw.c')])
D = ctypes.CDLL(LIB); D.embw_lim.argtypes = [ctypes.POINTER(ctypes.c_uint64), ctypes.POINTER(ctypes.c_uint64), ctypes.c_int, ctypes.c_long]
def rows(m):
    r = [0] * N
    for i in range(len(X)):
        if m >> i & 1: a, b = X[i]; r[a] |= 1 << b; r[b] |= 1 << a
    return r
def arr(r): return (ctypes.c_uint64 * (N * WD))(*[(x >> (64 * w)) & ((1 << 64) - 1) for x in r for w in range(WD)])
R = [rows(c[0]) for c in copies]; AR = [arr(r) for r in R]; IM = (ctypes.c_int * N)()
DS = [sorted((bin(x).count('1') for x in r), reverse=True) for r in R]
D.embw_img.argtypes = [ctypes.POINTER(ctypes.c_int)]
keys = [None] * K
for kk, k in cls.items(): keys[k] = kk
def even_ok(i, j):
    # chiral mode: the map found must be realisable by an even permutation; fine if either graph is achiral
    if not CHIRAL or keys[i][1] == 0 or keys[j][1] == 0: return True
    D.embw_img(IM); f = list(IM)
    return perm_parity(f) == 0
M = cp_model.CpModel(); V = [M.new_bool_var(f'c{k}') for k in range(K)]; nrel = 0
down = [0] * K
for j in sorted(range(K), key=lambda k: nedge[k]):
    got = 0
    for i in sorted((i for i in range(K) if nedge[i] < nedge[j]), key=lambda i: -nedge[i]):
        if got >> i & 1 or not all(x <= y for x, y in zip(DS[i], DS[j])): continue
        if any(a & ~b == 0 for a in copies[i] for b in copies[j]) or (D.embw_lim(AR[i], AR[j], N, 20000) and even_ok(i, j)):
            got |= (1 << i) | down[i]
    down[j] = got; b = got
    while b:
        i = (b & -b).bit_length() - 1; b &= b - 1; M.add_implication(V[j], V[i]); nrel += 1
full_c = cls.get(cert(X))   # K_n has odd automorphisms, so its key is the same in both modes
if full_c is not None: M.add(V[full_c] == 0)       # nontrivial: K_n itself is not in P
CORE = '--core' in sys.argv; Aa = []
for o, ex, qs, d, terms in conds:
    s = sum(v * V[k] for k, v in terms.items()); a = M.new_bool_var(''); Aa.append(a)
    if ex: M.add(s == d).only_enforce_if(a)
    else:
        for q in qs:
            z = M.new_int_var(-10 ** 6, 10 ** 6, ''); M.add(s == d + q * z).only_enforce_if(a)
    if not CORE: M.add(a == 1)
if CORE: M.add_assumptions(Aa)
S = cp_model.CpSolver(); S.parameters.max_time_in_seconds = 1800; S.parameters.num_workers = 2
st = S.solve(M)
res = {cp_model.OPTIMAL: 'feasible', cp_model.FEASIBLE: 'feasible', cp_model.INFEASIBLE: 'INFEASIBLE'}.get(st, 'unknown')
print(f"   {nrel} embedding relations -> {res} ({time.time()-t0:.0f}s)")
if CORE and st == cp_model.INFEASIBLE:
    core = set(S.sufficient_assumptions_for_infeasibility())
    for (o, ex, qs, d, terms), a in zip(conds, Aa):
        if a.index in core:
            print(f"   core: order {o}, {'exact' if ex else 'mod ' + str(qs)}, deficit {d}, spanning invariant classes <= B: {len(terms)}")
if OUT and res == 'feasible':
    sol = [[list(X[i]) for i in range(len(X)) if copies[k][0] >> i & 1] for k in range(K) if S.value(V[k])]
    json.dump({'n': N, 'B': B, 'spanning_members': sol}, open(OUT, 'w'))
    print(f"   solution: {len(sol)} spanning classes, by edges {sorted(collections.Counter(len(x) for x in sol).items())}")
