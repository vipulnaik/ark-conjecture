#!/usr/bin/env python3
"""linear_ark_42_ladder.py -- G* and mu*_chi for linear ARK at (n, q, k) = (4, 2, 2) (notes/linear-ark.md).
Coordinates: the 35 lines of PG(3,2); G = GL(4,2). Properties: GL-invariant, monotone, nontrivial; e_max = the
largest number of lines in a member. Classes of configurations are enumerated level by level up to BMAX lines.
Closure is exact: class(X) -> class(X minus one line), over every line of a representative.
  G*      = least B such that some property with e_max <= B has chi(Delta_P) = 1 (the trivial group's condition):
            chi = sum over classes C in P of |C| (-1)^(|C|-1).
  mu*_chi = max over tested H of the least B such that some property with e_max <= B has chi(P^H) = 1. Tested H:
            linear_ark_42.py's p-subgroups extended by normalising g, one per conjugacy invariant. Merging by the
            invariant can only lower the max, so the value printed is a lower bound.
usage: python3 linear_ark_42_ladder.py [BMAX]   (default 9)"""
import sys, os, itertools, numpy as np
from ortools.sat.python import cp_model
import ortools_quiet  # noqa: F401  (stops OR-Tools' per-call deprecation flood; see the module)
BMAX = int(sys.argv[1]) if len(sys.argv) > 1 else 9
HERE = os.path.dirname(os.path.abspath(__file__))
src = open(os.path.join(HERE, 'linear_ark_42.py')).read()
sys.argv = ['linear_ark_42.py', '35']
exec(src[:src.index('parts = set()')])
exec(src[src.index('# --- canonical class'):src.index('cls = {}; conds')])
def imgs(mm):
    img = np.zeros(20160, dtype=np.int64)
    for c in range(5): img |= T[:, c, (mm >> 7 * c) & 127]
    return img
# classes by level, with orbit sizes and exact immediate containments
level = {0: [0]}; osize = {0: 1}; down = {}
for b in range(1, BMAX + 1):
    cur = set()
    for r in level[b - 1]:
        for i in range(35):
            if not r >> i & 1: cur.add(canon(r | (1 << i)))
    level[b] = sorted(cur)
    for r in level[b]:
        osize[r] = 20160 // int((imgs(r) == r).sum())
        down[r] = {canon(r & ~(1 << i)) for i in range(35) if r >> i & 1}
    print(f"# level {b}: {len(level[b])} classes", flush=True)
allc = [r for b in range(1, BMAX + 1) for r in level[b]]
def solve(B, coeff):                 # exists GL-invariant down-closed P, e_max <= B, with sum coeff[C] x_C = 1 ?
    cs = [r for r in allc if bin(r).count('1') <= B]
    m = cp_model.CpModel(); x = {r: m.new_bool_var('') for r in cs}
    for r in cs:
        for d in down[r]:
            if d: m.add_implication(x[r], x[d])
    m.add(sum(coeff.get(r, 0) * x[r] for r in cs) == 1)
    s = cp_model.CpSolver(); s.parameters.max_time_in_seconds = 20; s.parameters.num_workers = 2
    st = s.solve(m)
    return {cp_model.OPTIMAL: True, cp_model.FEASIBLE: True, cp_model.INFEASIBLE: False}.get(st, None)
# G*
chi = {r: osize[r] * (-1) ** (bin(r).count('1') - 1) for r in allc}
gstar = next((B for B in range(1, BMAX + 1) if solve(B, chi)), None)
print(f"G*(4,2,2) = {gstar if gstar else '> %d' % BMAX}", flush=True)
# mu*_chi over tested H
parts = set(); GENS_OF = {}
for P in P_list:
    pg = gens_of(P) if len(P) > 1 else []
    for g in G:
        gi = inv(g)
        if all(comp(comp(g, xx), gi) in P for xx in pg):
            oo = orbits(pg + [g]); parts.add(oo); GENS_OF.setdefault(oo, pg + [g])
seen = {}
for o in parts:
    ms = [sum(1 << a for a in orb) for orb in o]
    seen.setdefault((tuple(sorted(canon(mm) for mm in ms)), len(o)), o)
print(f"# mu*_chi: {len(parts)} orbit partitions, {len(seen)} after the invariant", flush=True)
res = []
for o in seen.values():
    ms = [sum(1 << a for a in orb) for orb in o]; sizes = [len(a) for a in o]
    if min(sizes) > BMAX: res.append((None, sorted(sizes), min(sizes))); continue
    coeff = {}
    if len(o) > 16:                  # many orbits: count H-invariant members class by class instead of by union
        gens_o = next(gg for oo, gg in GENS_OF.items() if oo == o)
        msa = np.array(ms, dtype=np.int64)
        for r in allc:
            arr = np.unique(imgs(r)); keep = np.ones(len(arr), dtype=bool)
            for h in gens_o:
                Th = T[pidx[h]]; im = np.zeros_like(arr)
                for c in range(5): im |= Th[c][(arr >> 7 * c) & 127]
                keep &= im == arr
            X = arr[keep]
            if len(X):
                k = ((X[:, None] & msa[None, :]) == msa[None, :]).sum(1)
                v = int(((-1) ** (k - 1)).sum())
                if v: coeff[r] = v
    def dfs(i, cur, tot, k):         # unions of H-orbits with at most BMAX lines
        for j in range(i, len(ms)):
            if tot + sizes[j] <= BMAX:
                nm = cur | ms[j]; c = canon(nm); coeff[c] = coeff.get(c, 0) + (-1) ** k
                dfs(j + 1, nm, tot + sizes[j], k + 1)
    if len(o) <= 16: dfs(0, 0, 0, 0)
    lo, thr = min(sizes), None          # threshold in [lo, thr]: infeasible below lo, feasible at thr
    for B in range(min(sizes), BMAX + 1):
        v = solve(B, coeff)
        if v: thr = B; break
        if v is False and lo == B: lo = B + 1
    res.append((thr, sorted(sizes), lo))
    print(f"#   H orbits {sorted(sizes)}: threshold " + (f"{thr}" if thr == lo else f"in [{lo}, {thr if thr else '>' + str(BMAX)}]"), flush=True)
exact = [r for r in res if r[0] is not None and r[0] == r[2]]
loose = [r for r in res if not (r[0] is not None and r[0] == r[2])]
lb = max([r[2] for r in res] + [0]) if False else max([r[0] for r in exact] + [r[2] for r in loose] + [0])
print(f"mu*_chi(4,2,2) >= {max([r[0] for r in exact] + [0])} from exactly decided H;"
      f" {len(loose)} H only bounded (lower ends {sorted(set(r[2] for r in loose))})", flush=True)
from collections import Counter
print("# exact thresholds over tested H:", sorted(Counter(r[0] for r in exact).items()))
for r in loose: print("# bounded H, orbit sizes", r[1], ": threshold in", [r[2], r[0] if r[0] else '>%d' % BMAX])
