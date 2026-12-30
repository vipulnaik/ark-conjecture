"""M*_{nm,CR}(n) and M*_{nm,CR+bal}(n) for graphs, by asking whether some f with e_max <= E passes every
p-subgroup's congruence (all subgroups of a Sylow p-subgroup of S_n, every p) at once, with f constant on
iso classes; optionally with exact balance. Only graphs with <= E edges can be true, so each subgroup's
constraint runs over its fixed graphs with <= E edges. Usage: nm_minmax8.py n E"""
import sys, itertools, math
import pynauty
from ortools.sat.python import cp_model
import ortools_quiet  # noqa: F401  (stops OR-Tools' per-call deprecation flood; see the module)
from nm_ladder import primes_upto, young_sylow_candidates, group_elements, edge_orbits
from nm_exhaustive import subgroups
n, E = int(sys.argv[1]), int(sys.argv[2])
pairs = list(itertools.combinations(range(n), 2))
def cert(es):
    adj = {v: [] for v in range(n)}
    for a, b in es: adj[a].append(b); adj[b].append(a)
    g = pynauty.Graph(n, adjacency_dict=adj)
    return pynauty.certificate(g), g
classes = {}
def cls_of(es):
    c, g = cert(es)
    if c not in classes:
        _ag = pynauty.autgrp(g); aut = _ag[1] * 10 ** _ag[2]
        classes[c] = (len(es), round(math.factorial(n) / aut))
    return c
cons = []
for p in primes_upto(n):
    name, gens = max(young_sylow_candidates(n, p), key=lambda c: len(group_elements(n, c[1])))
    for H in subgroups(n, gens):
        if len(H) == 1: continue
        orbs, Ee, idx = edge_orbits(n, list(H))
        small = [o for o in orbs if len(o) <= E]
        cnt = {}
        def rec(i, chosen, sz):
            if i == len(small):
                es = [Ee[j] for o in chosen for j in o]
                c = cls_of(es); cnt[c] = cnt.get(c, 0) + (-1 if sz % 2 else 1); return
            rec(i + 1, chosen, sz)
            if sz + len(small[i]) <= E: rec(i + 1, chosen + [small[i]], sz + len(small[i]))
        rec(0, [], 0)
        cons.append((p, cnt))
# all classes with <= E edges, for the balance constraint
for k in range(E + 1):
    for es in itertools.combinations(pairs, k): pass
    break
print(f"n={n} E={E}: {len(cons)} subgroups, {len(classes)} classes met", flush=True)
for bal in (False, True):
    M = cp_model.CpModel(); x = {c: M.new_bool_var("") for c in classes}
    empty = cls_of([]); M.add(x[empty] == 1)
    for p, cnt in cons:
        k = M.new_int_var(-10**7, 10**7, ""); M.add(sum(v * x[c] for c, v in cnt.items()) == p * k)
    if bal:
        # need every class with <= E edges, not only those met as fixed graphs: enumerate by orderly growth
        allc = set([empty]); layer = {empty: []}
        for k in range(E):
            nl = {}
            for c, es in layer.items():
                for e in pairs:
                    if e in es: continue
                    es2 = es + [e]; c2 = cls_of(es2)
                    if c2 not in nl and c2 not in allc: nl[c2] = es2
            allc |= set(nl); layer = nl
        for c in allc:
            if c not in x: x[c] = M.new_bool_var("")
        M.add(sum((-1 if classes[c][0] % 2 else 1) * classes[c][1] * x[c] for c in allc) == 0)
    S = cp_model.CpSolver(); S.parameters.max_time_in_seconds = 300; S.parameters.num_workers = 2
    r = S.solve(M)
    print(f"  {'CR+bal' if bal else 'CR'} with e_max <= {E}: {S.status_name(r)}", flush=True)
