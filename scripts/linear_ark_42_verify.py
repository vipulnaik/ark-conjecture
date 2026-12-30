#!/usr/bin/env python3
"""linear_ark_42_verify.py -- check the surviving family of linear_ark_42.py against every tested subgroup.
n = 4, q = 2, k = 2: coordinates are the 35 two-dimensional subspaces of F_2^4. Reads the maximal classes from
outputs/linear_ark_42_P.txt, enumerates every GL(4,2)-class in their down-closure, and for each tested
H = P<g> (same p-subgroups as linear_ark_42.py, no orbit limit, H = 1 included) computes
chi(P^H) = sum over nonempty H-invariant X in P of (-1)^(#H-orbits in X - 1), by class: for each class, its members
are the GL-images of its representative, filtered for H-invariance. A violation (chi != 1) is a valid refutation
of this family. Violating partitions with <= CUT orbits (env VERIFY_CUT, default 17) are appended to outputs/linear_ark_42_extra.txt,
which linear_ark_42.py adds as conditions on its next run. Partitions are deduplicated exactly (conjugate H give the same chi, but conjugates are not merged,
so every tested H is checked). usage: python3 linear_ark_42_verify.py"""
import sys, os, numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
src = open(os.path.join(HERE, 'linear_ark_42.py')).read()
sys.argv = ['linear_ark_42.py', '35']
exec(src[:src.index('parts = set()')])
exec(src[src.index('# --- canonical class'):src.index('cls = {}; conds')])
def imgs(mm):
    img = np.zeros(20160, dtype=np.int64)
    for c in range(5): img |= T[:, c, (mm >> 7 * c) & 127]
    return img
maxl = [int(l) for l in open(os.path.join(HERE, '..', 'outputs', 'linear_ark_42_P.txt')) if not l.startswith('#')]
# down-closure, by GL-class
Pcls = set(); stack = [canon(mm) for mm in maxl]
while stack:
    c = stack.pop()
    if c in Pcls: continue
    Pcls.add(c)
    for i in range(35):
        if c >> i & 1 and c != (1 << i): stack.append(canon(c & ~(1 << i)))
print(f"# family: {len(maxl)} maximal classes, {len(Pcls)} GL-classes in the down-closure", flush=True)
members = {c: np.unique(imgs(c)) for c in Pcls}             # every configuration in P, grouped by class
print(f"# configurations in P: {sum(len(v) for v in members.values())}", flush=True)
def apply(h, arr):                                          # image of an array of masks under group element h
    Th = T[pidx[h]]; out = np.zeros_like(arr)
    for c in range(5): out |= Th[c][(arr >> 7 * c) & 127]
    return out
allp = {}
for P in P_list:
    pg = gens_of(P) if len(P) > 1 else []
    for g in G:
        gi = inv(g)
        if all(comp(comp(g, xx), gi) in P for xx in pg):
            o = orbits(pg + [g]); allp.setdefault(o, pg + [g])
print(f"# tested H: {len(allp)} distinct orbit partitions", flush=True)
bad = []; chis = {}
for o, gens in allp.items():
    ms = np.array([sum(1 << a for a in orb) for orb in o], dtype=np.int64); chi = 0
    for c, arr in members.items():
        keep = np.ones(len(arr), dtype=bool)
        for h in gens: keep &= apply(h, arr) == arr
        X = arr[keep]
        if len(X):
            k = ((X[:, None] & ms[None, :]) == ms[None, :]).sum(1)  # H-orbits inside X (X is a union of orbits)
            chi += int(((-1) ** (k - 1)).sum())
    chis[len(o)] = chis.get(len(o), set()) | {chi}
    if chi != 1: bad.append((len(o), chi, o))
print(f"# violations: {len(bad)} of {len(allp)} partitions", flush=True)
print("# chi values by number of H-orbits:", {r: sorted(v) for r, v in sorted(chis.items())})
EX = os.path.join(HERE, '..', 'outputs', 'linear_ark_42_extra.txt')
old = [l for l in open(EX)] if os.path.exists(EX) else []
CUT = int(os.environ.get('VERIFY_CUT', 17))
new = [repr(o) + "\n" for r, chi, o in bad if r <= CUT]
open(EX, 'w').write("".join(dict.fromkeys(old + new)))
print(f"# appended {len(new)} violating partitions with <= {CUT} orbits to outputs/linear_ark_42_extra.txt")
