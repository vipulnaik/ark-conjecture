#!/usr/bin/env python3
"""ocr_small.py -- every Oliver-chi-resistant (OCR) property on a small ground set, by exhaustive exact solving.

Ground set X: the pairs, arcs or triples of [n] (|X| <= 24 or so: every subset of X is enumerated).  Symmetry group
S = S_n or A_n (A_n: chiral properties).  A property is a nonempty down-closed family of subsets of X, invariant
under S, containing every singleton, and not containing X.  Unknowns: one 0/1 variable per S-orbit of subsets.
Constraints:
  - down-closure (every one-element deletion of a class representative);
  - for each Oliver class H of S (GAP list, ConjugacyClassesSubgroups(S) with OliverData readings, the trivial group
    included): chi(Delta_P^H) = sum over nonempty H-invariant subsets in P of (-1)^(#H-orbits + 1) equals 1
    (exact reading), or is 1 mod each top prime q.
All solutions are enumerated by CP-SAT.  For each one the script prints its size, e_max, maximal classes, and
whether it is S_n-invariant (relevant for A_n runs: an S_n-invariant solution is an ordinary graph property).
usage: [EMAX=B] python3 ocr_small.py GROUPFILE N pairs|arcs|triples S|A [MAXSOL [SECONDS]]
(EMAX=B restricts to properties with e_max <= B, so an INFEASIBLE status is M*_OCR > B for this setting, exactly.)
"""
import sys, json, itertools, time
import numpy as np
from scipy.sparse import coo_matrix
from scipy.sparse.csgraph import connected_components
from ortools.sat.python import cp_model

GF, N, ACT, SYM = sys.argv[1], int(sys.argv[2]), sys.argv[3], sys.argv[4]
MAXSOL = int(sys.argv[5]) if len(sys.argv) > 5 else 10000
t0 = time.time()
X = {'pairs': list(itertools.combinations(range(N), 2)), 'arcs': list(itertools.permutations(range(N), 2)),
     'triples': list(itertools.combinations(range(N), 3))}[ACT]
m = len(X); idx = {x: i for i, x in enumerate(X)}
def act(g, x):
    y = tuple(g[v] for v in x)
    return y if ACT == 'arcs' else tuple(sorted(y))
def perm_on_X(g): return [idx[act(g, x)] for x in X]
ALL = np.arange(2 ** m, dtype=np.int64)
def image(pX):
    out = np.zeros_like(ALL)
    for i, j in enumerate(pX): out |= ((ALL >> i) & 1) << j
    return out
# generators of S
if SYM == 'S': gens = [[1, 0] + list(range(2, N)), list(range(1, N)) + [0]]
else: gens = [[(v + 1) % 3 if v < 3 else v for v in range(N)]] + \
             [list(range(1, N)) + [0] if N % 2 else [0] + list(range(2, N)) + [1]]   # an n- or (n-1)-cycle, even
for g in gens: assert sorted(g) == list(range(N))
if SYM == 'A':
    def parity(g):
        s, seen = 0, set()
        for i in range(N):
            if i in seen: continue
            j, L = i, 0
            while j not in seen: seen.add(j); j = g[j]; L += 1
            s += L - 1
        return s % 2
    assert all(parity(g) == 0 for g in gens)
rows, cols = [], []
for g in gens:
    im = image(perm_on_X(g)); rows.append(ALL); cols.append(im)
A = coo_matrix((np.ones(len(gens) * len(ALL), dtype=np.int8), (np.concatenate(rows), np.concatenate(cols))), shape=(len(ALL),) * 2)
K, lab = connected_components(A, directed=True, connection='weak')
size = np.array([bin(x).count('1') for x in range(2 ** m)]) if m <= 16 else np.unpackbits(ALL.view(np.uint8).reshape(-1, 8), axis=1).sum(1)
rep = np.full(K, -1, dtype=np.int64); rep[lab[::-1]] = ALL[::-1]   # smallest member of each class
print(f"n={N} {ACT} sym={SYM}: |X|={m}, {K} classes ({time.time()-t0:.0f}s)", flush=True)
M = cp_model.CpModel(); V = [M.NewBoolVar(f'c{k}') for k in range(K)]
empty = lab[0]; full = lab[2 ** m - 1]
M.Add(V[empty] == 1); M.Add(V[full] == 0)
for i in range(m): M.Add(V[lab[1 << i]] == 1)
import os
if 'EMAX' in os.environ:               # optional budget: every member has at most EMAX elements
    for k in range(K):
        if size[rep[k]] > int(os.environ['EMAX']): M.Add(V[k] == 0)
for k in range(K):
    r = int(rep[k])
    for i in range(m):
        if r >> i & 1: M.AddImplication(V[k], V[lab[r & ~(1 << i)]])
ngroups = 0
for line in open(GF):
    o, ex, qs, gl = line.strip().split('|'); ex = ex == 'true'; qs = json.loads(qs); gl = json.loads(gl)
    if int(o) == 1:     # trivial group: the global chi, over every nonempty subset
        coef = np.bincount(lab[1:], weights=np.where(size[1:] % 2 == 1, 1, -1), minlength=K).astype(np.int64)
    else:
        P = [perm_on_X(g + list(range(len(g), N))) for g in gl]
        par = list(range(m))
        def f(a):
            while par[a] != a: par[a] = par[par[a]]; a = par[a]
            return a
        for p in P:
            for i, j in enumerate(p): par[f(i)] = f(j)
        orbs = {}
        for i in range(m): orbs.setdefault(f(i), 0); orbs[f(i)] |= 1 << i
        orbs = list(orbs.values()); coef = np.zeros(K, dtype=np.int64)
        for r in range(1, len(orbs) + 1):
            for F in itertools.combinations(orbs, r):
                coef[lab[sum(F)]] += 1 if r % 2 else -1
    nz = np.nonzero(coef)[0]
    chi = sum(int(coef[k]) * V[k] for k in nz)
    if ex: M.Add(chi == 1)
    else:
        for q in qs:
            z = M.NewIntVar(-10 ** 9, 10 ** 9, ''); M.Add(chi == 1 + q * z)
    ngroups += 1
print(f"{ngroups} Oliver classes ({time.time()-t0:.0f}s)", flush=True)

class CB(cp_model.CpSolverSolutionCallback):
    def __init__(s): super().__init__(); s.sols = []
    def on_solution_callback(s):
        s.sols.append([k for k in range(K) if s.Value(V[k])])
        if len(s.sols) >= MAXSOL: s.StopSearch()
S = cp_model.CpSolver(); S.parameters.enumerate_all_solutions = True; S.parameters.num_workers = 1
S.parameters.max_time_in_seconds = float(sys.argv[6]) if len(sys.argv) > 6 else 3600
cb = CB(); st = S.Solve(M, cb)
print(f"status {S.StatusName(st)}: {len(cb.sols)} OCR properties ({time.time()-t0:.0f}s)")
# S_n-invariance test for A_n runs: an odd permutation maps classes to classes
odd = image(perm_on_X([1, 0] + list(range(2, N))))
for s in cb.sols:
    ins = set(s); members = int(sum(np.count_nonzero(lab == k) for k in s)) - 1
    emax = max(int(size[rep[k]]) for k in s)
    maxi = [k for k in s if not any(int(rep[k]) | (1 << i) != int(rep[k]) and lab[int(rep[k]) | (1 << i)] in ins for i in range(m))]
    sinv = all(lab[odd[int(rep[k])]] in ins for k in s)
    print(json.dumps({'classes': len(s), 'labelled_members': members, 'emax': emax, 'Sn_invariant': sinv,
                      'maximal': [[list(X[i]) for i in range(m) if int(rep[k]) >> i & 1] for k in maxi]}))
