#!/usr/bin/env python3
"""forcing_gen.py -- the forcing system of forcing10.py for a general ground set: graphs, digraphs or 3-graphs.

A property P is a down-closed, S_n-invariant family of subsets of the ground set (pairs, arcs = ordered pairs of
distinct points, or triples), with e_max <= B.  For every Oliver class H in the table (oliver_tom_action.g output)
with at most CAP nonempty unions of its orbits of size <= B, chi(Delta_P^H) = sum over those unions S lying in P of
(-1)^(|S|-1) must be 1 (exact reading) or 1 mod each top prime q.  Unknowns: one 0/1 per isomorphism class of
the unions that occur; constraints: the chi conditions, and down-closure.
INFEASIBLE at B proves M*_OCR > B for that ground set (groups left out by CAP only drop constraints).

Isomorphism classes: pynauty certificates (graphs; digraphs; 3-graphs via the coloured vertex-triple incidence graph).
Down-closure: exact.  Every isomorphism class of a subgraph of a class representative is a variable, reached by
one-element deletions, with "in P implies child in P" per deletion, so no containment is missed.

With MAXNODES=m (default 300,000) the subgraph search stops creating new classes at m; links to classes not
already present are dropped, which only weakens the system, so INFEASIBLE stays sound (the output line says
whether the budget was hit).
With CHIRAL=1 the property is only A_n-invariant: classes are A_n-classes (an S_n-class splits in two when every
automorphism is even), and TOMFILE should list Oliver subgroups of A_n (oliver_tom_action.g with SYM := "A").
FORBID=2Km,Kmm (pairs) adds 'this graph is not in P' for the two half-cliques or the complete bisection graph.
usage: [MAXNODES=m] [CHIRAL=1] [FORBID=...] python3 forcing_gen.py TOMFILE N ACTION B [CAP=3000] [--core]   (ACTION: pairs | arcs | triples)
appends one line to ../outputs/forcing_<ACTION><N>.txt"""
import sys, json, time, itertools, collections
import pynauty
from ortools.sat.python import cp_model
import ortools_quiet  # noqa: F401  (stops OR-Tools' per-call deprecation flood; see the module)

args = [a for a in sys.argv[1:] if not a.startswith('--')]
TOM, N, ACT, B = args[0], int(args[1]), args[2], int(args[3])
CAP = int(args[4]) if len(args) > 4 else 3000
CORE = '--core' in sys.argv
import os
MAXNODES = int(os.environ.get('MAXNODES', 300000))
CHIRAL = os.environ.get('CHIRAL') == '1'
assert ACT in ('pairs', 'arcs', 'triples')
t0 = time.time()


def norm(e):                      # ground element, 0-based
    e = tuple(x - 1 for x in e)
    return e if ACT == 'arcs' else tuple(sorted(e))


def count(sizes):
    dp = [0] * (B + 1); dp[0] = 1
    for s in sizes:
        for v in range(B, s - 1, -1): dp[v] += dp[v - s]
    return sum(dp) - 1


def cert(es):
    es = sorted(es)
    if ACT == 'pairs':
        adj = {v: [] for v in range(N)}
        for a, b in es: adj[a].append(b); adj[b].append(a)
        g = pynauty.Graph(N, adjacency_dict=adj)
    elif ACT == 'arcs':
        adj = {v: [] for v in range(N)}
        for a, b in es: adj[a].append(b)
        g = pynauty.Graph(N, directed=True, adjacency_dict=adj)
    else:
        m = len(es); adj = {v: [] for v in range(N + m)}
        for i, t in enumerate(es):
            for v in t: adj[N + i].append(v)
        g = pynauty.Graph(N + m, adjacency_dict=adj,
                          vertex_coloring=[set(range(N)), set(range(N, N + m))] if m else [set(range(N))])
    key = (len(es), pynauty.certificate(g))
    if CHIRAL:                    # A_n-classes: split an S_n-class by the parity of the canonical relabelling,
        def par(perm):            # unless the automorphism group already contains an odd permutation
            perm = list(perm[:N]); seen = [False] * N; sign = 0
            for i in range(N):
                if not seen[i]:
                    j = i; L = 0
                    while not seen[j]: seen[j] = True; j = perm[j]; L += 1
                    sign ^= (L - 1) & 1
            return sign
        gens = pynauty.autgrp(g)[0]
        key += (-1 if any(par(h) for h in gens) else par(pynauty.canon_label(g)),)
    return key


rows = []
for line in open(TOM):
    p = line.strip().split('|')
    if len(p) < 6: continue
    orbs = [[norm(e) for e in o] for o in json.loads(p[5])]
    sz = [len(o) for o in orbs]
    if count(sz) > CAP: continue
    rows.append((int(p[0]), p[2] == 'true', json.loads(p[3]), orbs))

classes = {}; reps = []
conds = []
for order, exact, qs, orbs in rows:
    sz = [len(o) for o in orbs]; idx = sorted(range(len(orbs)), key=lambda i: sz[i])
    terms = collections.Counter()

    def rec(j, tot, S):
        for k in range(j, len(idx)):
            i = idx[k]
            if tot + sz[i] > B: break
            T = S + [i]; es = [e for t in T for e in orbs[t]]
            c = cert(es)
            if c not in classes: classes[c] = len(reps); reps.append(set(es))
            terms[classes[c]] += (-1) ** (len(T) - 1)
            rec(k + 1, tot + sz[i], T)
    rec(0, 0, [])
    conds.append((order, exact, qs, {k: v for k, v in terms.items() if v}))
K = len(reps)


# Down-closure, exactly: every isomorphism class of a subgraph of a class representative gets a variable, reached by
# deleting one element at a time (pynauty certificates), with "node in P implies child in P" for each deletion.
# P down-closed means exactly this, so the relation is complete (no embedding tests, nothing dropped).
node = {}; nreps = []
def node_of(es):
    c = cert(es)
    if c not in node: node[c] = len(nreps); nreps.append(es); return node[c], True
    return node[c], False
frontier = []
for r in reps:
    k, new = node_of(tuple(sorted(r)))
    if new: frontier.append(k)
classvar = [node[cert(tuple(sorted(r)))] for r in reps]
M = cp_model.CpModel()
X = []
edges = []
while frontier:
    nxt = []
    for k in frontier:
        es = nreps[k]
        for i in range(len(es)):
            ch = es[:i] + es[i + 1:]
            if not ch: continue
            if len(nreps) >= MAXNODES and cert(ch) not in node:
                continue                       # budget reached: drop this link (sound: a constraint is dropped)
            c, new = node_of(ch)
            edges.append((k, c))
            if new: nxt.append(c)
    frontier = nxt
X = [M.new_bool_var('') for _ in nreps]
for a, b in set(edges): M.add_implication(X[a], X[b])
rel = len(set(edges))
# FORBID=2Km,Kmm,... (pairs only): require these named graphs out of P, to test which graph a solution relies on
for nm in filter(None, os.environ.get('FORBID', '').split(',')):
    h = N // 2
    es = {'2Km': [(a, b) for a in range(h) for b in range(a + 1, h)] + [(a + h, b + h) for a in range(h) for b in range(a + 1, h)],
          'Kmm': [(a, b + h) for a in range(h) for b in range(h)]}[nm]
    c = cert(tuple(sorted(es)))
    if c in node: M.add(X[node[c]] == 0); print('forbidding', nm)
conds = [(o, e, q, {classvar[k]: v for k, v in t.items()}) for o, e, q, t in conds]
A = []
for order, exact, qs, terms in conds:
    chi = sum(v * X[k] for k, v in terms.items())
    a = M.new_bool_var('')
    if exact: M.add(chi == 1).only_enforce_if(a)
    else:
        for q in qs:
            z = M.new_int_var(-10 ** 6, 10 ** 6, ''); M.add(chi == 1 + q * z).only_enforce_if(a)
    A.append(a)
M.add_assumptions(A)
S = cp_model.CpSolver(); S.parameters.max_time_in_seconds = 3600; S.parameters.num_workers = 2
st = S.solve(M)
verdict = {cp_model.INFEASIBLE: 'INFEASIBLE', cp_model.OPTIMAL: 'feasible', cp_model.FEASIBLE: 'feasible'}.get(st, S.status_name(st))
line = f"n={N} {'chiral ' if CHIRAL else ''}{ACT} B={B} CAP={CAP}{' FORBID=' + os.environ['FORBID'] if os.environ.get('FORBID') else ''}: {len(rows)} groups, {K} classes, {len(nreps)} subgraph classes{' (MAXNODES hit)' if len(nreps) >= MAXNODES else ''}, {rel} deletion edges -> {verdict} ({time.time()-t0:.0f}s)"
if CORE and st == cp_model.INFEASIBLE:
    keep = [i for i, a in enumerate(A) if a.index in set(S.sufficient_assumptions_for_infeasibility())]
    for i in list(keep):
        t = [j for j in keep if j != i]
        M.clear_assumptions(); M.add_assumptions([A[j] for j in t])
        if cp_model.CpSolver().solve(M) == cp_model.INFEASIBLE: keep = t
    line += '\n  core: ' + str([(conds[i][0], 'exact' if conds[i][1] else f'mod {conds[i][2]}', sorted(len(o) for o in rows[i][3])) for i in keep])
print(line)
open(f"../outputs/forcing_{'chiral_' if CHIRAL else ''}{ACT}{N}.txt", 'a').write(line + '\n')
