"""m_F(r, p) for fixed r and growing p: the least E such that 1 + (signed labelled counts on r points of some iso
classes with <= E edges, the complete graph on r points allowed) is 0 mod p. For p larger than every such subset
sum it equals M_bal(r), the exact-balance value. Usage: nm_fixedpts_r.py R_MAX P1 P2 ..."""
import sys, itertools, math
import pynauty
def classes(r):
    pairs = list(itertools.combinations(range(r), 2))
    def g_of(es):
        adj = {v: [] for v in range(r)}
        for a, b in es: adj[a].append(b); adj[b].append(a)
        return pynauty.Graph(r, adjacency_dict=adj)
    layer = {pynauty.certificate(g_of([])): []}; out = []
    for k in range(1, len(pairs) + 1):
        nl = {}
        for es in layer.values():
            for e in pairs:
                if e in es: continue
                es2 = es + [e]; c = pynauty.certificate(g_of(es2))
                if c not in nl: nl[c] = es2
        for es in nl.values():
            ag = pynauty.autgrp(g_of(es)); out.append((k, (-1) ** k * (math.factorial(r) // round(ag[1] * 10 ** ag[2]))))
        layer = nl
    return out
R = int(sys.argv[1]); P = [int(x) for x in sys.argv[2:]]
for r in range(2, R + 1):
    cl = classes(r); row = []
    for p in P:
        if p <= r: row.append("—"); continue
        reach = {1 % p}; val = None
        for E in range(1, r * (r - 1) // 2 + 1):
            for k, v in cl:
                if k == E: reach |= {(x + v) % p for x in reach}
            if 0 in reach: val = E; break
        row.append(val)
    print(f"r={r}: " + "  ".join(f"p={p}:{v}" for p, v in zip(P, row)), flush=True)
