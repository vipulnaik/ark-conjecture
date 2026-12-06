#!/usr/bin/env python3
"""ocr_check.py -- test one named property against every Oliver class (ocr_small.py's ground sets and group files).

The property is a Python predicate on a set S of ground elements (tuples), given on the command line; it must be
invariant under the symmetry group and down-closed (both are checked).  For each Oliver class H the script evaluates
chi(Delta_P^H) = sum over nonempty H-invariant S in P of (-1)^(#H-orbits in S + 1), the trivial group giving the
global chi, and reports the classes whose reading fails.
Or give "max:[set, set, ...]" (each set a list of ground elements): P is then the down-closure of the symmetry images
of these sets.
usage: python3 ocr_check.py GROUPFILE N pairs|arcs|triples S|A "PREDICATE"
  e.g. "all(set(a) & set(b) for a in S for b in S)"        (intersecting 3-uniform families)"""
import sys, json, itertools
import numpy as np

GF, N, ACT, SYM, PRED = sys.argv[1], int(sys.argv[2]), sys.argv[3], sys.argv[4], sys.argv[5]
X = {'pairs': list(itertools.combinations(range(N), 2)), 'arcs': list(itertools.permutations(range(N), 2)),
     'triples': list(itertools.combinations(range(N), 3))}[ACT]
m = len(X); idx = {x: i for i, x in enumerate(X)}
ALL0 = np.arange(2 ** m)
if PRED.startswith('max:'):
    # the down-closure of the given generating sets and all their images under the symmetry group
    Gall = [g for g in itertools.permutations(range(N))
            if SYM == 'S' or sum(1 for i in range(N) for j in range(i + 1, N) if g[i] > g[j]) % 2 == 0]
    def act0(g, x):
        y = tuple(g[v] for v in x); return y if ACT == 'arcs' else tuple(sorted(y))
    gensets = eval(PRED[4:]); masks = set()
    for T in gensets:
        for g in Gall: masks.add(sum(1 << idx[act0(g, tuple(x))] for x in T))
    inP = np.zeros(2 ** m, dtype=bool)
    for M in masks: inP |= (ALL0 & ~M) == 0
else:
    pred = eval('lambda S: ' + PRED)
    inP = np.zeros(2 ** m, dtype=bool)
    for mask in range(2 ** m):
        inP[mask] = bool(pred([X[i] for i in range(m) if mask >> i & 1]))
assert inP[0], "empty set must be in P"
# down-closed?
for i in range(m):
    bit = 1 << i; ms = np.arange(2 ** m)[(np.arange(2 ** m) & bit) != 0]
    assert not np.any(inP[ms] & ~inP[ms ^ bit]), "not down-closed"
def act(g, x):
    y = tuple(g[v] for v in x); return y if ACT == 'arcs' else tuple(sorted(y))
gens = [[1, 0] + list(range(2, N)), list(range(1, N)) + [0]] if SYM == 'S' else \
       [[(v + 1) % 3 if v < 3 else v for v in range(N)], (list(range(1, N)) + [0]) if N % 2 else [0] + list(range(2, N)) + [1]]
ALL = np.arange(2 ** m)
for g in gens:
    im = np.zeros_like(ALL)
    for i, x in enumerate(X): im |= ((ALL >> i) & 1) << idx[act(g, x)]
    assert np.array_equal(inP[im], inP), "not invariant"
pc = np.array([bin(x).count('1') for x in range(2 ** m)])
fails = []; total = 0
for line in open(GF):
    o, ex, qs, gl = line.strip().split('|'); ex = ex == 'true'; qs = json.loads(qs); gl = json.loads(gl)
    if int(o) == 1:
        chi = int(np.sum(np.where(pc[1:] % 2 == 1, 1, -1) * inP[1:]))
    else:
        par = list(range(m))
        def f(a):
            while par[a] != a: par[a] = par[par[a]]; a = par[a]
            return a
        for g in gl:
            g = g + list(range(len(g), N))
            for i, x in enumerate(X): par[f(i)] = f(idx[act(g, x)])
        orbs = {}
        for i in range(m): orbs[f(i)] = orbs.get(f(i), 0) | (1 << i)
        orbs = list(orbs.values()); chi = 0
        for r in range(1, len(orbs) + 1):
            for F in itertools.combinations(orbs, r):
                if inP[sum(F)]: chi += 1 if r % 2 else -1
    ok = chi == 1 if ex else all((chi - 1) % q == 0 for q in qs)
    total += 1
    if not ok: fails.append((int(o), 'exact' if ex else f'mod {qs}', chi))
print(f"{PRED}: members {int(inP.sum()) - 1}, e_max {int(pc[inP].max())}; fails {len(fails)} of {total} Oliver classes", fails[:12])
