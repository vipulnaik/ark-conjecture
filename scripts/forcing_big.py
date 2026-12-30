#!/usr/bin/env python3
"""forcing_big.py -- forcing10.py's restricted threshold system for n beyond emb.c's 31 vertices (burnside-ring-view.md 7.5).

Same system as forcing10.py: classes are the isomorphism classes (nauty certificates) of the graphs F with at most B
edges that are unions of pair orbits of some listed group; each group contributes its Oliver condition on
chi = sum over invariant graphs of (-1)^{#orbits+1} [graph in property]; a property is down-closed, so an
embedding i -> j gives X_j => X_i.  Only the embedding test differs: an embedding is recorded when it is
found by literal containment (up to FORCING_COPIES = 50 labelled copies per class) of edge sets on the common point labelling (all family groups act on the same
labelled set {0,1} x F_q), between any labelled copies of the two classes met while enumerating,
or else by embw.c's step-limited search (FORCING_EMBLIMIT steps, default 20000).  Missing relations only weaken the system, so INFEASIBLE stays valid;
feasible proves nothing (as always).
usage: FORCING_N=98 FORCING_TOM=groups.txt python3 forcing_big.py B [CAP] [--core]"""
import sys, os, json, time, itertools
import pynauty
from ortools.sat.python import cp_model
import ortools_quiet  # noqa: F401  (stops OR-Tools' per-call deprecation flood; see the module)

N = int(os.environ['FORCING_N']); B = int(sys.argv[1]); CAP = int(sys.argv[2]) if len(sys.argv) > 2 and sys.argv[2][0] != '-' else 10**6
CORE = '--core' in sys.argv

def subsets(sizes, B):
    """nonempty index sets F of orbits with total size <= B"""
    out = []
    def rec(k, F, s):
        if k == len(sizes):
            if F: out.append(tuple(F))   # nonempty only, as in chi_level10.subsets
            return
        rec(k + 1, F, s)
        if s + sizes[k] <= B: rec(k + 1, F + [k], s + sizes[k])
    rec(0, [], 0); return out

def cert(edges):
    adj = {v: [] for v in range(N)}
    for a, b in edges: adj[a].append(b); adj[b].append(a)
    return pynauty.certificate(pynauty.Graph(N, adjacency_dict=adj))

rows = []
for line in open(os.environ['FORCING_TOM']):
    p = line.strip().split('|')
    if len(p) < 6: continue
    orbs = json.loads(p[5]); sizes = [len(o) for o in orbs]
    rows.append((int(p[0]), p[2] == 'true', json.loads(p[3]), orbs))
cls = {}; esets = []; nedge = []; COPIES = int(os.environ.get('FORCING_COPIES', 50)); conds = []; t0 = time.time(); skipped = 0
for order, exact, qs, orbs in rows:
    sizes = [len(o) for o in orbs]
    dp = [0] * (B + 1); dp[0] = 1
    for x in sizes:
        for v in range(B, x - 1, -1): dp[v] += dp[v - x]
    if sum(dp) - 1 > CAP: skipped += 1; continue          # counted before enumerating
    Fs = subsets(sizes, B)
    terms = {}
    for F in Fs:
        edges = [(a - 1, b - 1) for i in F for a, b in orbs[i]]
        c = cert(edges); m = 0
        for a, b in edges: m |= 1 << (a * N + b if a < b else b * N + a)
        if c not in cls: cls[c] = len(esets); esets.append([m]); nedge.append(len(edges))
        elif len(esets[cls[c]]) < COPIES: esets[cls[c]].append(m)   # labelled copies met (edge sets as bitmasks), up to COPIES
        k = cls[c]; terms[k] = terms.get(k, 0) + (1 if len(F) % 2 else -1)
    conds.append((exact, qs, terms))
K = len(esets)
print(f'classes: {K} from {len(conds)} groups ({time.time()-t0:.0f}s)', file=sys.stderr, flush=True)
size = nedge
import ctypes, subprocess
_WD = (N + 63) // 64; _LIB = f'/tmp/libembw{_WD}.so'
if not os.path.exists(_LIB):
    subprocess.check_call(['gcc', '-O2', '-shared', '-fPIC', f'-DW={_WD}', '-o', _LIB, os.path.join(os.path.dirname(os.path.abspath(__file__)), 'embw.c')])
_D = ctypes.CDLL(_LIB); _D.embw_lim.argtypes = [ctypes.POINTER(ctypes.c_uint64), ctypes.POINTER(ctypes.c_uint64), ctypes.c_int, ctypes.c_long]
def rows_of(m):
    r = [0] * N
    while m:
        k = (m & -m).bit_length() - 1; m &= m - 1; a, b = divmod(k, N); r[a] |= 1 << b; r[b] |= 1 << a
    return r
def arr(r):
    return (ctypes.c_uint64 * (N * _WD))(*[(x >> (64 * i)) & ((1 << 64) - 1) for x in r for i in range(_WD)])
R = [rows_of(s[0]) for s in esets]; A_ = [arr(r) for r in R]
DS = [sorted((bin(x).count('1') for x in r), reverse=True) for r in R]
_IM = (ctypes.c_int * N)()
EMBLIM = int(os.environ.get('FORCING_EMBLIMIT', 20000))
M = cp_model.CpModel(); X = [M.new_bool_var('') for _ in range(K)]; nrel = 0; nlit = 0; nsearch = 0
down = [0] * K
for j in sorted(range(K), key=lambda i: size[i]):
    got = 0
    for i in sorted((i for i in range(K) if size[i] < size[j]), key=lambda i: -size[i]):
        if got >> i & 1: continue
        if not all(x <= y for x, y in zip(DS[i], DS[j])): continue
        if any(a & ~b == 0 for a in esets[i] for b in esets[j]): got |= (1 << i) | down[i]; nlit += 1; continue
        if _D.embw_lim(A_[i], A_[j], N, EMBLIM):
            _D.embw_img(_IM); f = list(_IM)                       # check the map: injective, edges to edges
            assert len(set(f)) == N and all(R[j][f[a]] >> f[b] & 1 for a in range(N) for b in range(N) if R[i][a] >> b & 1)
            got |= (1 << i) | down[i]; nsearch += 1
    down[j] = got; b = got
    while b:
        i = (b & -b).bit_length() - 1; b &= b - 1
        M.add_implication(X[j], X[i]); nrel += 1
A = []
for exact, qs, terms in conds:
    a = M.new_bool_var(''); A.append(a)
    chi = sum(v * X[k] for k, v in terms.items())
    if exact: M.add(chi == 1).only_enforce_if(a)
    else:
        for q in qs:
            z = M.new_int_var(-10**6, 10**6, ''); M.add(chi == 1 + q * z).only_enforce_if(a)
    if not CORE: M.add(a == 1)
if CORE: M.add_assumptions(A)
S = cp_model.CpSolver(); S.parameters.max_time_in_seconds = 1800; S.parameters.num_workers = 2
st = S.solve(M)
res = {cp_model.OPTIMAL: 'feasible', cp_model.FEASIBLE: 'feasible', cp_model.INFEASIBLE: 'INFEASIBLE'}.get(st, 'unknown')
print(f"n={N} B={B} CAP={CAP}: {len(conds)} groups ({skipped} over CAP), {K} graph classes, {nrel} embedding relations ({nlit} literal, {nsearch} by search, EMBLIMIT={EMBLIM}) -> {res} ({time.time()-t0:.0f}s)")
if CORE and st == cp_model.INFEASIBLE:
    core = [i for i, a in enumerate(A) if a.index in set(S.sufficient_assumptions_for_infeasibility())]
    print("core rows:", core)
