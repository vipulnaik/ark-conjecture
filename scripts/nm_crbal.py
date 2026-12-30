"""M*_{nm,CR}(n) and M*_{nm,CR+bal}(n) for graphs in the class-size formulation (rv-mismatched-endpoints.md §3a):
f iso-invariant with f(empty) = 1 and true only on graphs with <= E edges (so f(K_n) = 0); with
S = sum_X (-1)^{e(X)} |X| f(X), CR asks S = 0 mod every prime <= n, and CR + bal asks S = 0. Reports
feasibility at the given budgets; with SHOW=1, a solution with fewest true classes. Usage: nm_crbal.py n E1 [E2 ...]"""
import sys, itertools, math
import pynauty
from ortools.sat.python import cp_model
import ortools_quiet  # noqa: F401  (stops OR-Tools' per-call deprecation flood; see the module)
import os
SHOW = os.environ.get('SHOW') == '1'
n = int(sys.argv[1]); budgets = [int(x) for x in sys.argv[2:]]
pairs = list(itertools.combinations(range(n), 2))
def g_of(es):
    adj = {v: [] for v in range(n)}
    for a, b in es: adj[a].append(b); adj[b].append(a)
    return pynauty.Graph(n, adjacency_dict=adj)
primorial = 1
for p in range(2, n + 1):
    if all(p % d for d in range(2, p)): primorial *= p
layer = {pynauty.certificate(g_of([])): []}; cls = []; reps = []
for k in range(1, max(budgets) + 1):
    nl = {}
    for es in layer.values():
        for e in pairs:
            if e in es: continue
            es2 = es + [e]; c = pynauty.certificate(g_of(es2))
            if c not in nl: nl[c] = es2
    for es in nl.values():
        ag = pynauty.autgrp(g_of(es)); cls.append((k, math.factorial(n) // round(ag[1] * 10 ** ag[2]))); reps.append(es)
    layer = nl
    print(f"  level {k}: {len(nl)} classes", flush=True)
for E in budgets:
    for mode in ("CR", "CR+bal"):
        M = cp_model.CpModel(); sub = [(k, s) for k, s in cls if k <= E]
        x = [M.new_bool_var("") for _ in sub]
        S = 1 + sum((-1) ** k * s * xi for (k, s), xi in zip(sub, x))
        if mode == "CR":
            B = 1 + sum(s for _, s in sub); q = M.new_int_var(-(B // primorial) - 1, B // primorial + 1, ""); M.add(S == primorial * q)
        else: M.add(S == 0)
        sol = cp_model.CpSolver(); sol.parameters.max_time_in_seconds = 240; sol.parameters.num_workers = 2
        if SHOW: M.minimize(sum(x))
        r = sol.solve(M)
        print(f"n={n} E={E} {mode}: {sol.status_name(r)} ({len(sub)} classes)", flush=True)
        if SHOW and r in (cp_model.OPTIMAL, cp_model.FEASIBLE):
            import networkx as nx
            for i, xi in enumerate(x):
                if sol.value(xi):
                    G = nx.Graph(reps[i]); comps = sorted((len(c), G.subgraph(c).number_of_edges()) for c in nx.connected_components(G))
                    print(f"    true: {cls[i][0]} edges, |X| = {cls[i][1]}, components (vertices, edges) {comps}, edges {reps[i]}")
