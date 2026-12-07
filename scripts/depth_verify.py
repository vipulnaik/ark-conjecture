#!/usr/bin/env python3
"""depth_verify.py -- independent check of a (not necessarily monotone) property given as class representatives of
its 1-set (nonevasive_search.py OUT file): close under S_n or A_n, then compute the exact deterministic decision-tree
depth D by dynamic programming over all 3^m subcubes, and report f(empty), f(full), D, m, and whether the 1-set is
also S_n-invariant.  usage: python3 depth_verify.py FILE N pairs|arcs S|A   or   FILE N points GROUPFILE (all elements, 0-based)"""
import sys, itertools, ast
from functools import lru_cache
F, N, ACT, SYM = sys.argv[1], int(sys.argv[2]), sys.argv[3], sys.argv[4]
X = list(range(N)) if ACT == 'points' else list(itertools.permutations(range(N), 2)) if ACT == 'arcs' else list(itertools.combinations(range(N), 2))
m = len(X); idx = {x: i for i, x in enumerate(X)}
def im(g, e):
    if ACT == 'points': return g[e]
    return (g[e[0]], g[e[1]]) if ACT == 'arcs' else tuple(sorted((g[e[0]], g[e[1]])))
def even(g): return sum(1 for i in range(N) for j in range(i + 1, N) if g[i] > g[j]) % 2 == 0
G = [list(ast.literal_eval(l)) for l in open(SYM) if l.strip()] if ACT == 'points' else [g for g in itertools.permutations(range(N)) if SYM == 'S' or even(g)]
ones = set()
for l in open(F):
    es = [e if ACT == 'points' else tuple(e) for e in ast.literal_eval(l)]
    for g in G: ones.add(sum(1 << idx[im(g, e)] for e in es))
Sn = ACT != 'points' and all(sum(1 << idx[im(g, X[i])] for i in range(m) if x >> i & 1) in ones for x in ones for g in itertools.permutations(range(N)))
@lru_cache(maxsize=None)
def D(fixed, val):   # fixed: bitmask of queried coordinates, val: their values
    free = [i for i in range(m) if not fixed >> i & 1]
    if not free: return 0
    # constant on the subcube?
    vals = set()
    for k in range(1 << len(free)):
        x = val | sum(1 << free[j] for j in range(len(free)) if k >> j & 1); vals.add(x in ones)
        if len(vals) > 1: break
    if len(vals) == 1: return 0
    return 1 + min(max(D(fixed | 1 << i, val), D(fixed | 1 << i, val | 1 << i)) for i in free)
d = D(0, 0)
print(f'{F}: {len(ones)} labelled members, f(empty)={int(0 in ones)}, f(full)={int((1 << m) - 1 in ones)}, D={d} of m={m}, S_n-invariant={Sn}')
