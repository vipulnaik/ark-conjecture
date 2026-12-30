#!/usr/bin/env python3
"""collapse_exact.py -- exact collapsibility test for a simplicial complex, by CP-SAT.

A finite simplicial complex is collapsible iff it has an acyclic matching (discrete Morse function) whose only
unmatched (critical) face is a vertex: the matching gives the collapse sequence, and a collapse sequence gives such a
matching.  Encoding: one Boolean per codimension-one pair sigma < tau of nonempty faces (matched or not); every face
in at most one matched pair; exactly one unmatched face, and it is a vertex; acyclicity by an integer height h with
h(sigma) > h(tau) on matched pairs and h(tau) > h(sigma) on unmatched ones (a potential exists iff the modified Hasse
diagram has no directed cycle).  FEASIBLE is a collapse certificate (checked by replaying it); INFEASIBLE proves the
complex is not collapsible.  Unlike the greedy collapses of ocr_collapse_explore.py, the answer does not depend on an
order.

usage: python3 collapse_exact.py SOLUTIONS.jsonl[.gz] S|A INDEX [SECONDS [WORKERS]]   (graph properties on pairs, n = 6)
       python3 collapse_exact.py --test                                        (controls: cone, circle, simplex)
The decisive control is a contractible non-collapsible complex: solution 395, certified non-collapsible by
ocr_noncollapsible.py, must come out INFEASIBLE."""
import sys, json, gzip, itertools, time
from ortools.sat.python import cp_model
import ortools_quiet  # noqa: F401  (stops OR-Tools' per-call deprecation flood; see the module)

def solve(F, seconds=600, workers=2):
    F = sorted({frozenset(f) for f in F if f}, key=lambda f: (len(f), sorted(f)))
    ix = {f: i for i, f in enumerate(F)}
    E = [(ix[f - {x}], i) for i, f in enumerate(F) if len(f) > 1 for x in f]
    M = cp_model.CpModel()
    m = [M.new_bool_var('') for _ in E]
    h = [M.new_int_var(0, len(F), '') for _ in F]
    inc = [[] for _ in F]
    for k, (a, b) in enumerate(E):
        inc[a].append(m[k]); inc[b].append(m[k])
        M.add(h[a] >= h[b] + 1).only_enforce_if(m[k])
        M.add(h[b] >= h[a] + 1).only_enforce_if(m[k].negated())
    crit = []
    for i, f in enumerate(F):
        c = M.new_bool_var(''); crit.append(c)
        M.add(sum(inc[i]) + c == 1)             # matched exactly once, or critical
        if len(f) > 1: M.add(c == 0)            # only a vertex may be critical
    M.add(sum(crit) == 1)
    S = cp_model.CpSolver(); S.parameters.max_time_in_seconds = seconds; S.parameters.num_workers = workers
    t = time.time(); st = S.solve(M)
    res = {'faces': len(F), 'pairs': len(E), 'status': S.status_name(st), 'seconds': round(time.time() - t, 1)}
    if st in (cp_model.OPTIMAL, cp_model.FEASIBLE):   # replay: repeatedly remove a matched pair whose lower face is free
        mate = {}
        for k, (a, b) in enumerate(E):
            if S.value(m[k]): mate[a] = b
        live = set(range(len(F))); cof = {i: set() for i in live}
        for a, b in E: cof[a].add(b)
        todo = [a for a in mate if len(cof[a]) == 1]
        while todo:
            a = todo.pop()
            if a not in live or a not in mate or mate[a] not in live or cof[a] != {mate[a]}: continue
            b = mate[a]
            if cof[b]: continue
            live -= {a, b}
            for g in F[b]:
                lo = ix.get(F[b] - {g})
                if lo is not None and lo in live:
                    cof[lo].discard(b)
                    if len(cof[lo]) == 1 and lo in mate: todo.append(lo)
            for g in F[a]:
                lo = ix.get(F[a] - {g})
                if lo is not None and lo in live:
                    cof[lo].discard(a)
                    if len(cof[lo]) == 1 and lo in mate: todo.append(lo)
            if a in mate:
                pass
        res['replay_ok'] = len(live) == 1
    return res

def pair_faces(path, sym, k):
    N = 6; X = list(itertools.combinations(range(N), 2)); idx = {x: i for i, x in enumerate(X)}
    op = gzip.open if path.endswith('.gz') else open
    sols = [json.loads(l) for l in op(path, 'rt') if l.startswith('{')]
    even = lambda g: sum(1 for i in range(N) for j in range(i + 1, N) if g[i] > g[j]) % 2 == 0
    G = [g for g in itertools.permutations(range(N)) if sym == 'S' or even(g)]
    F = set()
    for Mx in sols[k]['maximal']:
        for g in G:
            s = sorted(idx[tuple(sorted((g[a], g[b])))] for a, b in Mx)
            for r in range(1, len(s) + 1): F.update(frozenset(c) for c in itertools.combinations(s, r))
    return F

def closure(facets):
    F = set()
    for f in facets:
        for r in range(1, len(f) + 1): F.update(frozenset(c) for c in itertools.combinations(f, r))
    return F

if __name__ == '__main__':
    if sys.argv[1] == '--test':
        print('cone (collapsible)', solve(closure([(0, 1, 9), (1, 2, 9), (2, 0, 9)]), 60))
        print('circle (not collapsible)', solve(closure([(0, 1), (1, 2), (2, 0)]), 60))
        print('tetrahedron (collapsible)', solve(closure([(0, 1, 2, 3)]), 60))
    else:
        k = int(sys.argv[3]); sec = float(sys.argv[4]) if len(sys.argv) > 4 else 600
        wk = int(sys.argv[5]) if len(sys.argv) > 5 else 2
        r = solve(pair_faces(sys.argv[1], sys.argv[2], k), sec, wk); r['i'] = k; print(json.dumps(r), flush=True)
