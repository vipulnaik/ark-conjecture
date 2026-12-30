#!/usr/bin/env python3
"""template_forcing.py -- structured candidates: Iso_n plus spanning subgraphs of given template graphs (session log 116).

P = Iso_n (all graphs with an isolated vertex) together with a down-closed choice of spanning graphs, each a subgraph
of some image of a template (e.g. 2K_5).  Spanning graphs that are not subgraphs of a template image are excluded.
Unknowns: one 0/1 variable per isomorphism class of spanning template subgraphs.  For each Oliver class H, the
H-invariant spanning members are the spanning unions of H-orbitals inside core_H(T) = the largest H-invariant subgraph
of a template image T; their signed sum must equal the deficit d_H = 1 - chi(Iso^H), exactly or mod each top prime.
Groups with more than CAP such unions are skipped (reported); the trivial group always is.  Down-closure among the
classes as in relative_forcing.py.  INFEASIBLE: no property of this shape satisfies the groups used.  Feasible: a
candidate, to be checked on the skipped groups (and the global chi) before it means anything.
With --small B0 the pool also holds every spanning graph with at most B0 edges.
usage: python3 template_forcing.py GROUPFILE N TEMPLATES.json [CAP] [--solution OUT.json] [--core] [--small B0]
  TEMPLATES.json: a list of edge lists, e.g. [[[0,1],[0,2],...]]"""
import sys, json, itertools, collections, os, ctypes, subprocess, time
import pynauty
from ortools.sat.python import cp_model
import ortools_quiet  # noqa: F401  (stops OR-Tools' per-call deprecation flood; see the module)

GF, N, TF = sys.argv[1], int(sys.argv[2]), sys.argv[3]
CAP = int(sys.argv[4]) if len(sys.argv) > 4 and not sys.argv[4].startswith('--') else 200000
OUT = sys.argv[sys.argv.index('--solution') + 1] if '--solution' in sys.argv else None
SMALL = int(sys.argv[sys.argv.index('--small') + 1]) if '--small' in sys.argv else 0
t0 = time.time()
X = list(itertools.combinations(range(N), 2)); idx = {x: i for i, x in enumerate(X)}; FULL = (1 << N) - 1
def emask(E): return sum(1 << idx[tuple(sorted(e))] for e in E)
def cert(m):
    adj = {v: [] for v in range(N)}
    for i in range(len(X)):
        if m >> i & 1: a, b = X[i]; adj[a].append(b); adj[b].append(a)
    return pynauty.certificate(pynauty.Graph(N, adjacency_dict=adj))
def cover(m):
    c = 0
    for i in range(len(X)):
        if m >> i & 1: a, b = X[i]; c |= (1 << a) | (1 << b)
    return c
# all images of the templates
images = set()
for T in json.load(open(TF)):
    for g in itertools.permutations(range(N)):
        images.add(emask([(g[a], g[b]) for a, b in T]))
images = list(images)
print(f"{len(images)} template images ({time.time()-t0:.0f}s)", flush=True)

cls = {}; rep = []; conds = []; skipped = []
for line in open(GF):
    o, ex, qs, gl = line.strip().split('|'); o = int(o)
    gens = [g + list(range(len(g), N)) for g in json.loads(gl)]
    par = list(range(N))
    def f(a):
        while par[a] != a: par[a] = par[par[a]]; a = par[a]
        return a
    for g in gens:
        for v in range(N): par[f(v)] = f(g[v])
    sizes = list(collections.Counter(f(v) for v in range(N)).values())
    d = 1 - sum((1 if r % 2 else -1) for r in range(1, len(sizes) + 1) for S in itertools.combinations(sizes, r) if sum(S) <= N - 2)
    par = list(range(len(X)))
    for g in gens:
        for i, (a, b) in enumerate(X): par[f(i)] = f(idx[tuple(sorted((g[a], g[b])))])
    ob = collections.defaultdict(int)
    for i in range(len(X)): ob[f(i)] |= 1 << i
    orbs = list(ob.values())
    if o == 1: skipped.append((o, 'trivial')); continue
    cores = set()
    for T in images:
        cores.add(tuple(k for k, om in enumerate(orbs) if om & ~T == 0))
    cores = [c for c in cores if not any(set(c) < set(e) for e in cores)]
    total = sum(2 ** len(c) for c in cores)
    if total > CAP: skipped.append((o, total)); continue
    members = set()
    if SMALL:      # also every spanning invariant graph with at most SMALL edges
        sizes_o = [bin(om).count('1') for om in orbs]
        dp = [0] * (SMALL + 1); dp[0] = 1
        for z in sizes_o:
            for v in range(SMALL, z - 1, -1): dp[v] += dp[v - z]
        if sum(dp) - 1 > CAP: skipped.append((o, 'small:' + str(sum(dp) - 1))); continue
        def rec(k, m, r, tot):
            if k == len(orbs):
                if r and cover(m) == FULL: members.add((m, r))
                return
            rec(k + 1, m, r, tot)
            if tot + sizes_o[k] <= SMALL: rec(k + 1, m | orbs[k], r + 1, tot + sizes_o[k])
        rec(0, 0, 0, 0)
    for c in cores:
        for r in range(1, len(c) + 1):
            for F in itertools.combinations(c, r):
                m = 0
                for k in F: m |= orbs[k]
                if cover(m) == FULL: members.add((m, r))
    terms = collections.Counter()
    for m, r in members:
        cc = cert(m)
        if cc not in cls: cls[cc] = len(rep); rep.append(m)
        terms[cls[cc]] += 1 if r % 2 else -1
    conds.append((o, ex == 'true', json.loads(qs), d, dict(terms)))
K = len(rep)
print(f"{len(conds)} groups used, {len(skipped)} skipped, {K} spanning template classes ({time.time()-t0:.0f}s)", flush=True)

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
ne = [bin(m).count('1') for m in rep]; AR = [arr(rows(m)) for m in rep]
M = cp_model.CpModel(); V = [M.new_bool_var('') for _ in range(K)]; nrel = 0; down = [0] * K
for j in sorted(range(K), key=lambda k: ne[k]):
    got = 0
    for i in sorted((i for i in range(K) if ne[i] < ne[j]), key=lambda i: -ne[i]):
        if got >> i & 1: continue
        if rep[i] & ~rep[j] == 0 or D.embw_lim(AR[i], AR[j], N, 200000):
            got |= (1 << i) | down[i]
    down[j] = got; b = got
    while b:
        i = (b & -b).bit_length() - 1; b &= b - 1; M.add_implication(V[j], V[i]); nrel += 1
# a spanning template subgraph whose spanning subgraphs are not all template classes is still fine: those are excluded,
# so it must be excluded too.  Enforce: if a class has a spanning one-edge deletion outside the pool, it is 0.
known = set(cls)
for k in range(K):
    for i in range(len(X)):
        if rep[k] >> i & 1:
            s = rep[k] & ~(1 << i)
            if cover(s) == FULL and bin(s).count('1') > SMALL and cert(s) not in known: M.add(V[k] == 0); break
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
print(f"{nrel} embedding relations -> {res} ({time.time()-t0:.0f}s); skipped: {skipped[:8]}{' ...' if len(skipped) > 8 else ''}")
if CORE and st == cp_model.INFEASIBLE:
    cs = set(S.sufficient_assumptions_for_infeasibility())
    for (o, ex, qs, d, terms), a in zip(conds, Aa):
        if a.index in cs: print(f"   core: order {o}, {'exact' if ex else 'mod ' + str(qs)}, deficit {d}, {len(terms)} classes, max signed reach {sum(abs(v) for v in terms.values())}")
if OUT and res == 'feasible':
    sol = [[list(X[i]) for i in range(len(X)) if rep[k] >> i & 1] for k in range(K) if S.value(V[k])]
    json.dump({'n': N, 'templates': json.load(open(TF)), 'spanning_members': sol}, open(OUT, 'w'))
    print(f"solution: {len(sol)} spanning classes, by edges {sorted(collections.Counter(len(x) for x in sol).items())}")
