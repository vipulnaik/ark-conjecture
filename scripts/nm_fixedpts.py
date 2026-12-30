"""m(p) when p does not divide n(n - 1). Let r = n mod p (2 <= r <= p - 1). A Sylow p-subgroup of S_n fixes exactly
r points F, and by the class-size lemma and Lucas the iso-level congruence reduces to graphs on F:
    1 + sum over nonempty graphs H on the r points of F of (-1)^{e(H)} g([H]) = 0 (mod p),
with g iso-invariant on r-vertex graphs (the complete graph on F is allowed: it is not K_n). So m(p) depends
only on (r, p) and is at most M_bal(r), the least e_max of an iso-invariant g on r vertices with g(empty) = 1 and
signed count exactly 0. This computes M_bal(r) by CP-SAT over the iso classes with <= E edges.
Usage: nm_fixedpts.py R_MIN R_MAX [E_START]"""
import sys, itertools, math
import pynauty
from ortools.sat.python import cp_model
import ortools_quiet  # noqa: F401  (stops OR-Tools' per-call deprecation flood; see the module)
def classes_upto(r, E):
    pairs = list(itertools.combinations(range(r), 2))
    def g_of(es):
        adj = {v: [] for v in range(r)}
        for a, b in es: adj[a].append(b); adj[b].append(a)
        return pynauty.Graph(r, adjacency_dict=adj)
    layer = {pynauty.certificate(g_of([])): []}; out = []
    for k in range(1, E + 1):
        nl = {}
        for es in layer.values():
            for e in pairs:
                if e in es: continue
                es2 = es + [e]; c = pynauty.certificate(g_of(es2))
                if c not in nl: nl[c] = es2
        out += [(k, math.factorial(r) // round(pynauty.autgrp(g_of(es))[1] * 10 ** pynauty.autgrp(g_of(es))[2])) for es in nl.values()]
        layer = nl
    return out
for r in range(int(sys.argv[1]), int(sys.argv[2]) + 1):
    N = r * (r - 1) // 2; val = None
    for E in range(int(sys.argv[3]) if len(sys.argv) > 3 else 1, N + 1):
        cl = classes_upto(r, E)
        M = cp_model.CpModel(); x = [M.new_bool_var("") for _ in cl]
        M.add(1 + sum((-1) ** k * c * xi for (k, c), xi in zip(cl, x)) == 0)
        S = cp_model.CpSolver(); S.parameters.max_time_in_seconds = 120; S.parameters.num_workers = 2
        if S.solve(M) in (cp_model.OPTIMAL, cp_model.FEASIBLE): val = E; break
    print(f"r={r}: M_bal(r) = {val}", flush=True)
