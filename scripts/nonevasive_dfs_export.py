#!/usr/bin/env python3
"""nonevasive_dfs_export.py -- data for nonevasive_dfs.c: the S_n-orbits of partial graphs on n vertices, each with its
children (one pair per unknown edge: that edge absent / present), and for complete graphs their isomorphism class.
Output (int32, binary): K, C, then per orbit: k (unknown count), and either the class id (k = 0) or k child pairs;
then the class ids of the empty and complete graphs and the edge count of each class.
--points: the coordinates are N points acted on by an arbitrary transitive group (first query WLOG point 0).
usage: python3 nonevasive_dfs_export.py N LAB.npy OUT.bin [--second A B | --points]"""
import sys, itertools
import numpy as np
N = int(sys.argv[1]); lab = np.load(sys.argv[2]); T = None
POINTS = '--points' in sys.argv   # coordinates are N points (any group, lab from nonevasive_search.py --group)
X = list(range(N)) if POINTS else list(itertools.combinations(range(N), 2)); m = len(X); T = 3 ** m
idx = {x: i for i, x in enumerate(X)}
reps = np.unique(lab); pos = {int(r): k for k, r in enumerate(reps)}
cls = {}; out = []
for r in reps:
    r = int(r); d = [(r // 3 ** i) % 3 for i in range(m)]; free = [i for i in range(m) if d[i] == 2]
    if not free:
        cls.setdefault(r, len(cls)); out += [0, cls[r]]
    else:
        out.append(len(free))
        for i in free: out += [pos[int(lab[r - 2 * 3 ** i])], pos[int(lab[r - 3 ** i])]]
empty, full = cls[int(lab[0])], cls[int(lab[(T - 1) // 2])]
edges = [0] * len(cls)
for r, c in cls.items(): edges[c] = sum(1 for i in range(m) if (r // 3 ** i) % 3 == 1)
root = pos[int(lab[T - 1])]
data = np.array([len(reps), len(cls), root, empty, full] + edges + out, dtype=np.int32)
data.tofile(sys.argv[3]); print(len(reps), "orbits,", len(cls), "classes; root", root)
# OUT.comp: the complement class of each class (for nonevasive_dfs.c --selfdual)
comp = [0] * len(cls)
for r, c in cls.items():
    rc = sum((1 - (r // 3 ** i) % 3) * 3 ** i for i in range(m)); comp[c] = cls[int(lab[rc])]
np.array(comp, dtype=np.int32).tofile(sys.argv[3] + '.comp')
# required subcubes: the root and both halves along edge 0 (all first queries are equivalent under S_n), plus an optional
# guessed second level: --second A B with A, B in {a, d} = the second query in the absent / present half is adjacent (a)
# or disjoint (d) to edge 0 (the two orbits of the edge stabiliser).  A non-evasive tree may be assumed to have one of
# the four shapes; every required subcube is then non-evasive, hence balanced.  Appended to OUT.parity:
# R, then per subcube its orbit id and C signed-count coefficients.
e0 = 0 if POINTS else idx[(0, 1)]
if not POINTS: ea, ed = idx[(1, 2)], idx[(2, 3)]
req = [((), ()), ((e0,), ()), ((), (e0,))]
if '--second' in sys.argv:
    A, B = sys.argv[sys.argv.index('--second') + 1], sys.argv[sys.argv.index('--second') + 2]
    for base0, base1, kind in [((e0,), (), A), ((), (e0,), B)]:
        e2 = ea if kind == 'a' else ed
        req += [(base0 + (e2,), base1), (base0, base1 + (e2,))]
code = np.zeros(1 << m, dtype=np.int64)
for i in range(m): code += ((np.arange(1 << m) >> i) & 1) * 3 ** i
cl = np.array([cls[int(lab[int(c)])] for c in code])
sg = np.where(np.array([bin(x).count('1') for x in range(1 << m)]) % 2 == 0, 1, -1)
A_ = np.arange(1 << m); outp = [len(req)]
for z, o in req:
    F0 = sum(1 << i for i in z); F1 = sum(1 << i for i in o)
    sel = ((A_ & F0) == 0) & ((A_ & F1) == F1)
    rc = sum((2 if i not in z and i not in o else (1 if i in o else 0)) * 3 ** i for i in range(m))
    outp.append(pos[int(lab[rc])])
    outp += list(np.bincount(cl[sel], weights=sg[sel], minlength=len(cls)).astype(int))
np.array(outp, dtype=np.int32).tofile(sys.argv[3] + '.parity')
print(len(req), "required subcubes written")
