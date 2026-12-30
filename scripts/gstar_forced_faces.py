#!/usr/bin/env python3
"""gstar_forced_faces.py -- which faces does the Smith congruence of the translations of two blocks of size m
(m = p prime, n = 2m) force into every chi = 1 graph property at the minimal budget?  (threshold-beyond-mu.md §6.1)

Q = Z_p x Z_p acting by translation on two blocks of p points.  Its orbitals: (p-1)/2 distance classes inside each
block (p-cycles) and p cross classes (perfect matchings between the blocks), all of size p.  An N*(Q)-invariant
complex on the orbitals with every face of total size <= B = 2p (so at most two orbitals per face) must have
chi = 1 (mod p).  For each N*-orbit of 2-orbital faces, test whether excluding it makes that impossible: such faces
are FORCED, and the graphs they span must lie in every chi = 1 property with e_max <= 2p.
usage: python3 gstar_forced_faces.py p"""
import sys, itertools
from ortools.sat.python import cp_model
import ortools_quiet  # noqa: F401  (stops OR-Tools' per-call deprecation flood; see the module)
p = int(sys.argv[1]); m = p; n = 2 * m
sys.argv = ['x', '2x', str(m)]
src = open('pgroup_levels.py').read().split('\nif TWO:\n    (pp')[0]
exec(src)
# orbitals of the translations (points 1..n; block A = 1..m, block B = m+1..2m)
orbs = {}
for a, b in itertools.combinations(range(1, n + 1), 2):
    ia, ib = (a - 1) % m, (b - 1) % m; ba, bb = (a - 1) // m, (b - 1) // m
    if ba == bb: key = ('A' if ba == 0 else 'B', min((ib - ia) % m, (ia - ib) % m))
    else: key = ('X', (ib - ia) % m)
    orbs.setdefault(key, []).append((a, b))
keys = sorted(orbs); orbitals = [orbs[k] for k in keys]; t = len(orbitals)
gens = nstar_gens(orbitals)
def act(g, F): return frozenset(g[i] for i in F)
faces = [frozenset()] + [frozenset([i]) for i in range(t)] + [frozenset(c) for c in itertools.combinations(range(t), 2)]
rep = {}
for F in faces:
    if F in rep: continue
    orb = {F}; st = [F]
    while st:
        y = st.pop()
        for g in gens:
            z = act(g, y)
            if z not in orb: orb.add(z); st.append(z)
    for y in orb: rep[y] = F
reps = sorted(set(rep.values()), key=len); size = {F: sum(1 for y in rep if rep[y] == F) for F in reps}
def solve(exclude=None):
    M = cp_model.CpModel(); X = {F: M.new_bool_var('') for F in reps if F}
    for F in X:
        for i in F:
            G = F - {i}
            if G: M.add_implication(X[F], X[rep[G]])
    if exclude is not None: M.add(X[exclude] == 0)
    z = M.new_int_var(-10 ** 6, 10 ** 6, '')
    M.add(sum((1 if len(F) % 2 else -1) * size[F] * X[F] for F in X) == 1 + p * z)
    S = cp_model.CpSolver(); S.parameters.max_time_in_seconds = 60
    return S.status_name(S.solve(M))
print(f'p = {p}: {t} orbitals {keys}; {len(reps) - 1} N*-orbits of faces with <= 2 orbitals; budget 2p feasible: {solve()}')
for F in reps:
    if len(F) == 2 and solve(F) == 'INFEASIBLE':
        print('  FORCED face', [keys[i] for i in sorted(F)], f'(orbit of {size[F]} faces)')
# all minimal choices of 2-orbital face orbits that admit a solution (enumerated over subsets of the 2-face orbits)
two = [F for F in reps if len(F) == 2]
print('  2-orbital face orbits:', [(i, [keys[j] for j in sorted(F)], size[F]) for i, F in enumerate(two)])
def feasible_with(chosen):
    M = cp_model.CpModel(); X = {F: M.new_bool_var('') for F in reps if F}
    for F in X:
        for i in F:
            G = F - {i}
            if G: M.add_implication(X[F], X[rep[G]])
    for i, F in enumerate(two): M.add(X[F] == (1 if i in chosen else 0))
    z = M.new_int_var(-10 ** 6, 10 ** 6, '')
    M.add(sum((1 if len(F) % 2 else -1) * size[F] * X[F] for F in X) == 1 + p * z)
    S = cp_model.CpSolver(); S.parameters.max_time_in_seconds = 20
    return S.status_name(S.solve(M)) in ('OPTIMAL', 'FEASIBLE')
sols = [set(c) for r in range(len(two) + 1) for c in itertools.combinations(range(len(two)), r) if feasible_with(set(c))]
minimal = [s for s in sols if not any(o < s for o in sols)]
print('  minimal feasible choices of 2-orbital face orbits:', [sorted(s) for s in minimal])
if len(sys.argv) > 2: pass
# graph-closed choices: a property contains a face iff it contains the face's graph, so faces whose orbital unions
# are isomorphic graphs come together.  Group the 2-orbital face orbits by graph isomorphism and test every union.
import pynauty
def gcert(F):
    adj = {v: [] for v in range(n)}
    for j in F:
        for a, b in orbitals[j]: adj[a - 1].append(b - 1); adj[b - 1].append(a - 1)
    return pynauty.certificate(pynauty.Graph(n, adjacency_dict=adj))
classes = {}
for i, F in enumerate(two): classes.setdefault(gcert(F), []).append(i)
cl = list(classes.values())
def gname(F):
    return '+'.join(f"{k[0]}{k[1]}" for k in [keys[j] for j in sorted(F)])
print('  graph classes of 2-orbital faces:', [[gname(two[i]) for i in c] for c in cl])
for r in range(1, len(cl) + 1):
    for comb in itertools.combinations(range(len(cl)), r):
        ch = set(x for c in comb for x in cl[c])
        if feasible_with(ch): print('  FEASIBLE graph-closed choice:', [[gname(two[i]) for i in cl[c]] for c in comb])
