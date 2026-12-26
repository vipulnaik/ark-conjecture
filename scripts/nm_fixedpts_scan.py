"""How large can m(p) be for a prime p not dividing n(n - 1)? By the fixed-point reduction it depends only on
(r, p), r = n mod p in [2, p - 1], through the signed labelled counts (-1)^e C(r, s) s!/|Aut| of the graphs
without isolated vertices (s vertices, e edges). Scans every prime 5 <= p < PMAX and every r, and reports the
distribution of the least E with 0 in 1 + (subset sums of the classes with <= E edges) mod p.
Usage: nm_fixedpts_scan.py PMAX EMAX"""
import sys, itertools, math
from collections import Counter
import networkx as nx
from networkx.algorithms.isomorphism import GraphMatcher
PMAX, EMAX = int(sys.argv[1]), int(sys.argv[2])
classes = []
for e in range(1, EMAX + 1):
    seen = []
    for s in range(2, 2 * e + 1):
        P = list(itertools.combinations(range(s), 2))
        for es in itertools.combinations(P, e):
            G = nx.Graph(es)
            if G.number_of_nodes() != s or any(nx.is_isomorphic(G, H) for H in seen): continue
            seen.append(G)
            aut = sum(1 for _ in GraphMatcher(G, G).isomorphisms_iter())
            classes.append((e, s, math.factorial(s) // aut))
print(f"{len(classes)} classes with <= {EMAX} edges (no isolated vertices)")
dist = Counter(); worst = (0, None)
for p in range(5, PMAX):
    if any(p % d == 0 for d in range(2, int(p ** .5) + 1)): continue
    for r in range(2, p):
        reach = {1}; val = None
        for E in range(1, EMAX + 1):
            for e, s, lab in classes:
                if e == E and s <= r:
                    v = (-1) ** e * math.comb(r, s) * lab
                    reach |= {(x + v) % p for x in reach}
            if 0 in reach: val = E; break
        dist[val] += 1
        if val is None or val > worst[0]: worst = (val if val else 99, (p, r))
print("least E over all (p, r):", dict(sorted(dist.items(), key=lambda x: (x[0] is None, x[0] or 0))))
print("worst case:", worst)
