#!/usr/bin/env python3
"""rv_counting_level2.py -- necessary counting conditions for a Rivest-Vuillemin counterexample under ONE transitive
group G (all elements listed, 0-based, one per line), through the first LEVEL queries of a decision tree.

A non-evasive f with f(empty) = 1, f(X) = 0 has a tree that queries some point first (WLOG 0, G transitive) and then,
on each half x_0 = h, some point j_h (WLOG a representative of an orbit of the stabiliser G_0).  Every subcube a
non-evasive tree reaches must be balanced (signed count 0), and for every element g of prime-power order p^k fixing
the subcube's queried points, the signed count over the <g>-fixed sets of the subcube is 0 mod p.  Level 1 imposes
this on the cube and the two halves; each further level adds, below every subcube reached, a choice of next query (a selector
over orbit representatives of the pointwise stabiliser of the points queried so far) with the conditions on both
resulting subcubes.  The number of selectors grows quickly with LEVEL.  Variables: f on the G-orbits of subsets.
INFEASIBLE proves G admits no counterexample; feasible decides nothing.
usage: python3 rv_counting_level2.py ELEMENTFILE [LEVEL]     (default 2)"""
import sys, ast, numpy as np
from ortools.sat.python import cp_model
import ortools_quiet  # noqa: F401  (stops OR-Tools' per-call deprecation flood; see the module)
G = [list(ast.literal_eval(l)) for l in open(sys.argv[1]) if l.strip()]
LEVEL = int(sys.argv[2]) if len(sys.argv) > 2 else 2
n = len(G[0]); FULL = (1 << n) - 1; ALL = np.arange(1 << n, dtype=np.int64)
sgn = np.where(np.array([bin(x).count('1') for x in range(1 << n)]) % 2 == 0, 1, -1)
def img(p):
    o = np.zeros_like(ALL)
    for i, j in enumerate(p): o |= ((ALL >> i) & 1) << j
    return o
lab = ALL.copy()
for g in G: np.minimum(lab, img(g), out=lab)
cls, ci = np.unique(lab, return_inverse=True); K = len(cls)
def order(g):
    o, h = 1, g[:]
    while h != list(range(n)): h = [g[x] for x in h]; o += 1
    return o
def pp(o):
    for p in range(2, o + 1):
        if o % p == 0:
            while o % p == 0: o //= p
            return p if o == 1 else None
cyc = {}
for g in G:
    o = order(g)
    if o > 1 and pp(o):
        key = frozenset(tuple(h) for h in [g])
        cyc.setdefault(tuple(sorted(tuple(g) for _ in [0])), (g, pp(o)))
# one generator per cyclic subgroup (dedupe by the subgroup's element set)
subs = {}
for g in G:
    o = order(g); p = pp(o) if o > 1 else None
    if not p: continue
    els = []; h = g[:]
    for _ in range(o): els.append(tuple(h)); h = [g[x] for x in h]
    subs.setdefault(frozenset(els), (g, p))
gens = list(subs.values())
fixmask = [(img(g) == ALL, p, {i for i in range(n) if g[i] == i}) for g, p in gens]
M = cp_model.CpModel(); f = [M.new_bool_var('') for _ in range(K)]
M.add(f[ci[0]] == 1); M.add(f[ci[FULL]] == 0)
def lin(mask):
    co = np.bincount(ci[mask], weights=sgn[mask], minlength=K).astype(int)
    return sum(int(c) * f[k] for k, c in enumerate(co) if c)
ncon = 0
def conds(cube, fixedpts, lit=None):
    global ncon
    def add(expr, p=None):
        global ncon
        if p is None: c = M.add(expr == 0)
        else: z = M.new_int_var(-10 ** 6, 10 ** 6, ''); c = M.add(expr == p * z)
        if lit is not None: c.only_enforce_if(lit)
        ncon += 1
    add(lin(cube))
    for fm, p, fx in fixmask:
        if fixedpts <= fx:
            m = fm & cube
            if m.any(): add(lin(m), p)
full = np.ones(1 << n, bool); halves = [((ALL & 1) == h) for h in (0, 1)]
conds(full, set())
for h in (0, 1): conds(halves[h], {0})
def stabreps(pts):
    st = [g for g in G if all(g[q] == q for q in pts)]
    reps, seen = [], set(pts)
    for j in range(n):
        if j in seen: continue
        reps.append(j); seen |= {g[j] for g in st}
    return reps
def grow(cube, pts, lit, depth):
    """cube already constrained (enforced by lit); choose the next query among stabiliser-orbit reps."""
    if depth > LEVEL: return
    reps = stabreps(pts)
    if not reps: return
    sel = [M.new_bool_var('') for _ in reps]
    if lit is None: M.add_exactly_one(sel)
    else: M.add(sum(sel) == 1).only_enforce_if(lit); M.add(sum(sel) == 0).only_enforce_if(lit.negated())
    for s, j in zip(sel, reps):
        for b in (0, 1):
            sub = cube & (((ALL >> j) & 1) == b)
            conds(sub, pts | {j}, s)
            grow(sub, pts | {j}, s, depth + 1)
for h in (0, 1): grow(halves[h], {0}, None, 2)
S = cp_model.CpSolver(); S.parameters.max_time_in_seconds = 300; S.parameters.num_workers = 2
st = S.status_name(S.solve(M))
print(f'{sys.argv[1]}: degree {n}, |G| = {len(G)}, {K} classes, {len(gens)} cyclic p-subgroups, {ncon} constraints, level {LEVEL}: {st}')
