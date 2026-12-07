#!/usr/bin/env python3
"""ocr_verify_classes.py -- independent check of an OCR solution given as class representatives (forcing_exact.py
SOLUTION file): expand to labelled members under S_n or A_n, check down-closure on labelled sets, and evaluate
chi(Delta_P^H) for every Oliver class H of an oliver_classes_*.txt list (ConjugacyClassesSubgroups, not the table
of marks that forcing_exact.py reads).  Also reports e_max, the class count, the labelled count and the f-vector.
usage: python3 ocr_verify_classes.py SOLUTION GROUPFILE N pairs|arcs|triples S|A"""
import sys, json, itertools, ast
import numpy as np
SOL, GF, N, ACT, SYM = sys.argv[1], sys.argv[2], int(sys.argv[3]), sys.argv[4], sys.argv[5]
X = {'pairs': list(itertools.combinations(range(N), 2)), 'arcs': list(itertools.permutations(range(N), 2)),
     'triples': list(itertools.combinations(range(N), 3))}[ACT]
idx = {x: i for i, x in enumerate(X)}; m = len(X)
def act(g, x):
    y = tuple(g[v] for v in x); return y if ACT == 'arcs' else tuple(sorted(y))
def even(g): return sum(1 for i in range(N) for j in range(i + 1, N) if g[i] > g[j]) % 2 == 0
G = [g for g in itertools.permutations(range(N)) if SYM == 'S' or even(g)]
perm = {g: np.array([idx[act(g, x)] for x in X]) for g in G}
def img(masks, p):
    out = np.zeros_like(masks)
    for i in range(m): out |= ((masks >> np.uint64(i)) & np.uint64(1)) << np.uint64(int(p[i]))
    return out
reps = [tuple(tuple(e) for e in json.loads(l)) for l in open(SOL)]
rm = np.array([sum(1 << idx[e] for e in r) for r in reps], dtype=np.uint64)
mem = set()
for g in G: mem.update(img(rm, perm[g]).tolist())
mem.add(0)
M = np.array(sorted(mem), dtype=np.uint64); S = set(mem)
pc = np.array([bin(int(x)).count('1') for x in M])
bad = sum(1 for x in M.tolist() for i in range(m) if x >> i & 1 and (x & ~(1 << i)) not in S)
print(f'{len(reps)} classes, {len(M) - 1} labelled nonempty members, e_max {pc.max()}, down-closure violations {bad}')
print('f-vector (by size, from 0):', np.bincount(pc).tolist())
fails = 0; ng = 0
for line in open(GF):
    p = line.strip().split('|'); 
    if len(p) < 4: continue
    exact = p[1] == 'true'; qs = ast.literal_eval(p[2]); gens = ast.literal_eval(p[3])
    gens = [tuple(g + list(range(len(g), N))) for g in gens]
    gp = [np.array([idx[act(g, x)] for x in X]) for g in gens]
    inv = np.ones(len(M), dtype=bool)
    for q in gp: inv &= img(M, q) == M
    # orbits of <gens> on X
    seen = [False] * m; orbs = []
    for s in range(m):
        if seen[s]: continue
        o = [s]; seen[s] = True
        for a in o:
            for q in gp:
                b = int(q[a])
                if not seen[b]: seen[b] = True; o.append(b)
        orbs.append(o[0])
    Mi = M[inv]; Mi = Mi[Mi != 0]
    no = sum(((Mi >> np.uint64(r)) & np.uint64(1)).astype(np.int64) for r in orbs)
    chi = int(np.sum(np.where(no % 2 == 1, 1, -1)))
    ok = (chi == 1) if exact else all((chi - 1) % q == 0 for q in qs)
    ng += 1; fails += (not ok)
    if not ok: print('FAIL', p[0], 'exact' if exact else qs, 'chi', chi)
print(f'{ng} Oliver classes checked, {fails} failures')
