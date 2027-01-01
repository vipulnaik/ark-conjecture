#!/usr/bin/env python3
"""linear_ark_42_pcyclic.py -- every p-by-cyclic subgroup of GL(4,2) on the 35 lines of PG(3,2), up to conjugacy.

linear_ark_42.py tests H = <P, g> for 19 p-subgroup representatives P. This script enumerates H = <P, g> for
EVERY p-subgroup P up to conjugacy and every g normalising P, which is every p-by-cyclic subgroup:
  - 2-subgroups: all subgroups of the unitriangular Sylow 2-subgroup U (order 64), into which every 2-subgroup is
    conjugate (no dedupe of P is needed: duplicates collapse at the partition stage);
  - 3-subgroups: all subgroups of the Sylow 3-subgroup (order 9); 5 and 7: the cyclic Sylows; and the trivial group.
The orbit partitions of the lines are reduced to one per GL(4,2)-conjugacy class by an EXACT canonical form (the
lexicographically least sorted tuple of orbit masks over all 20,160 images), not an invariant. Partitions already
tested by linear_ark_42_verify_co.py (same P_list as linear_ark_42.py) are marked.

Output: outputs/linear_ark_42_pcyclic_partitions.txt, one untested class representative per line (repr of the
partition), and a summary. Then check them with:
    PARTITIONS=../outputs/linear_ark_42_pcyclic_partitions.txt JOBS=6 python3 linear_ark_42_verify_co.py
"""
import sys, os, numpy as np
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
src = open(os.path.join(HERE, 'linear_ark_42.py')).read()
sys.argv = ['linear_ark_42.py', '35']
exec(src[:src.index('parts = set()')])                     # G, lperm, close, comp, inv, orbits, P_list, U, S3, ...
# tested partitions, exactly as the verifiers build them
tested = set()
for P in P_list:
    pg = gens_of(P) if len(P) > 1 else []
    for g in G:
        gi = inv(g)
        if all(comp(comp(g, xx), gi) in P for xx in pg): tested.add(orbits(pg + [g]))
print(f"# tested partitions (exact): {len(tested)}", flush=True)
# all subgroups of U by joining elements
subs = {frozenset([E_])}; frontier = list(subs)
while frontier:
    nf = []
    for K in frontier:
        for u in U:
            if u in K: continue
            J = close(list(gens_of(K)) + [u]) if len(K) > 1 else close([u])
            if J not in subs: subs.add(J); nf.append(J)
    frontier = nf
subs3 = {frozenset([E_]), S3} | {close([g]) for g in S3 if g != E_}
p5 = close([next(g for g in G if order(g) == 5)]); p7 = close([next(g for g in G if order(g) == 7)])
PS = list(subs | subs3 | {p5, p7})
print(f"# p-subgroups enumerated: {len(subs)} inside U, {len(subs3)} inside the Sylow 3, plus C5, C7", flush=True)
# vectorised normaliser test
Garr = np.array(G, dtype=np.int64); Ginv = np.argsort(Garr, axis=1)
W = (16 ** np.arange(16)).astype(np.int64)
def key(p): return int(np.dot(np.array(p, dtype=np.int64), W))
parts = set()
for i, P in enumerate(PS):
    pg = gens_of(P) if len(P) > 1 else []
    Pk = np.array(sorted(key(p) for p in P), dtype=np.int64)
    ok = np.ones(len(G), dtype=bool)
    for h in pg:
        h = np.array(h, dtype=np.int64)
        conj = np.take_along_axis(Garr, h[Ginv], axis=1)      # g h g^-1
        ok &= np.isin(conj @ W, Pk)
    seen_cos = set()
    for gi in np.where(ok)[0]:
        g = G[gi]
        parts.add(orbits(pg + [g]))
    if i % 100 == 0: print(f"# {i + 1}/{len(PS)} p-subgroups, {len(parts)} partitions", flush=True)
print(f"# p-by-cyclic orbit partitions (exact): {len(parts)}", flush=True)
# exact canonical form up to GL(4,2)
def canon_part(o):
    ms = [sum(1 << a for a in orb) for orb in o]
    A = np.stack([imgs(m) for m in ms], axis=1)               # (20160, r) images of each orbit mask
    A.sort(axis=1)
    idx = np.lexsort(A.T[::-1]); return tuple(int(x) for x in A[idx[0]])
def imgs(mm):
    img = np.zeros(20160, dtype=np.int64)
    for c in range(5): img |= T[:, c, (mm >> 7 * c) & 127]
    return img
exec(src[src.index('# --- canonical class'):src.index('cls = {}; conds')].split('def cid')[0])   # builds T
canon_tested = {canon_part(o) for o in tested}
classes = {}
for o in parts: classes.setdefault(canon_part(o), o)
new = {c: o for c, o in classes.items() if c not in canon_tested}
print(f"# conjugacy classes of p-by-cyclic partitions: {len(classes)}; already tested: {len(classes) - len(new)}; new: {len(new)}", flush=True)
from collections import Counter
print("# new classes by orbit count:", dict(sorted(Counter(len(o) for o in new.values()).items())), flush=True)
OUT = os.path.join(HERE, '..', 'outputs', 'linear_ark_42_pcyclic_partitions.txt')
with open(OUT, 'w') as fh:
    fh.write("# untested p-by-cyclic orbit partitions of the 35 lines, one per GL(4,2)-conjugacy class (linear_ark_42_pcyclic.py)\n")
    for o in sorted(new.values(), key=len): fh.write(repr(o) + "\n")
print(f"# wrote {len(new)} partitions to outputs/linear_ark_42_pcyclic_partitions.txt", flush=True)
