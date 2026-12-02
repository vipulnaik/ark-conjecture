#!/usr/bin/env python3
"""check_core.py -- independent re-check of a forcing infeasibility claim on a small set of groups.

Shares no code with forcing10.py / chi_level10.py.  Given the group list (tom file) and group signatures
(order, sorted orbital sizes), it takes EVERY tom line matching a signature (extra genuine Oliver groups only add
conditions, so infeasibility of the larger set is still a proof), and:
  1. enumerates every union of the group's orbitals with at most B edges (labelled graphs);
  2. sorts them into isomorphism classes with networkx (Weisfeiler-Lehman hash buckets, then is_isomorphic),
     not pynauty;
  3. computes, per group, the coefficient of each class in chi(Delta^H): sum of (-1)^(number of orbitals - 1);
  4. computes the containment relation between classes EXACTLY (subgraph monomorphism decided by SAT, Glucose);
  5. solves "choose a down-closed set of classes with each group's reading satisfied" as a MILP with HiGHS
     (exact reading: sum = 1; mod-q reading: sum = 1 + q*z, z integer), not CP-SAT.
With EXACT_ONLY=1 the lines with a mod-q reading are dropped (fewer groups, so infeasibility is still a proof).
usage: [EXACT_ONLY=1] python3 check_core.py TOMFILE N B 'order:s1,s2,...' ...   -> prints classes, relations, and HiGHS status"""
import sys, os, json, itertools, collections
import networkx as nx
from networkx.algorithms import isomorphism as iso
import highspy
from pysat.solvers import Glucose4
from pysat.card import CardEnc

def embeds(big, small):
    """Exact subgraph-monomorphism test by SAT: an injective map V(small) -> V(big) sending edges to edges.
    Every vertex of small has an image; no two share one; an edge uv of small and a non-edge ab of big cannot have
    u -> a, v -> b."""
    n = N; var = lambda v, w: v * n + w + 1
    cl = []
    for v in range(n): cl.append([var(v, w) for w in range(n)])
    top = n * n
    for w in range(n):
        enc = CardEnc.atmost([var(v, w) for v in range(n)], 1, top_id=top); top = max(top, enc.nv); cl += enc.clauses
    non = [(a, b) for a in range(n) for b in range(n) if a != b and not big.has_edge(a, b)]
    for u, v in small.edges():
        for a, b in non:
            cl.append([-var(u, a), -var(v, b)])
        for a in range(n): cl.append([-var(u, a), -var(v, a)])
    with Glucose4(bootstrap_with=cl) as S: return S.solve()
tom, N, B = sys.argv[1], int(sys.argv[2]), int(sys.argv[3])
sigs = set()
for a in sys.argv[4:]:
    o, s = a.split(':'); sigs.add((int(o), tuple(sorted(int(x) for x in s.split(',')))))
rows = []
for ln, l in enumerate(open(tom)):
    p = l.strip().split('|')
    if len(p) < 6: continue
    orbs = json.loads(p[5]); key = (int(p[0]), tuple(sorted(len(o) for o in orbs)))
    if key in sigs and not (os.environ.get('EXACT_ONLY') and p[2] != 'true'): rows.append((ln, int(p[0]), p[2] == 'true', json.loads(p[3]), orbs))
print(f'{len(rows)} tom lines match {len(sigs)} signatures:', sorted(collections.Counter((r[1]) for r in rows).items()))
classes = []          # list of (graph, edges)
buckets = collections.defaultdict(list)
def cls_of(edges):
    g = nx.Graph(); g.add_nodes_from(range(N)); g.add_edges_from(edges)
    h = nx.weisfeiler_lehman_graph_hash(g, iterations=4) + f'/{len(edges)}'
    for c in buckets[h]:
        if nx.is_isomorphic(classes[c][0], g): return c
    classes.append((g, len(edges))); buckets[h].append(len(classes) - 1); return len(classes) - 1
conds = []
for ln, order, exact, qs, orbs in rows:
    sz = [len(o) for o in orbs]; terms = collections.Counter()
    idx = sorted(range(len(orbs)), key=lambda i: sz[i])
    def rec(j, tot, S):
        for k in range(j, len(idx)):
            i = idx[k]
            if tot + sz[i] > B: break
            T = S + [i]
            terms[cls_of([(a - 1, b - 1) for t in T for a, b in orbs[t]])] += (-1) ** (len(T) - 1)
            rec(k + 1, tot + sz[i], T)
    rec(0, 0, [])
    conds.append((ln, order, exact, qs, dict(terms)))
K = len(classes); print(K, 'classes', flush=True)
# necessary condition before VF2 (a filter only, so the relation stays exact): the sorted degree sequence of d is
# dominated termwise by that of c
deg = [sorted((x for _, x in g.degree()), reverse=True) for g, _ in classes]
rel = []
for c in range(K):
    for d in range(K):
        if classes[d][1] < classes[c][1] and all(a >= b for a, b in zip(deg[c], deg[d])) \
                and embeds(classes[c][0], classes[d][0]):
            rel.append((c, d))            # c in P implies d in P
    if c % 200 == 0: print(f'  containment row {c}/{K}', flush=True)
print(len(rel), 'containments')
h = highspy.Highs(); h.setOptionValue('output_flag', False)
inf = highspy.kHighsInf
for c in range(K): h.addVar(0, 1)
nz = K
for ln, order, exact, qs, terms in conds:
    if exact:
        h.addRow(1, 1, len(terms), list(terms.keys()), list(terms.values()))
    else:
        for q in qs:
            h.addVar(-1e6, 1e6); z = nz; nz += 1
            ks = list(terms.keys()) + [z]; vs = list(terms.values()) + [-q]
            h.addRow(1, 1, len(ks), ks, vs)
for c, d in rel: h.addRow(-inf, 0, 2, [c, d], [1, -1])
h.changeColsIntegrality(nz, list(range(nz)), [highspy.HighsVarType.kInteger] * nz)
h.run()
print('HiGHS:', h.modelStatusToString(h.getModelStatus()))
