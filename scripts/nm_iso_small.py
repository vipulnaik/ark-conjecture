"""Per-group iso value with an edge budget: for each p-group H, the least E such that some f with
f(empty)=1, constant on iso classes, true only on graphs with <= E edges, satisfies H's congruence.
(E < C(n,2) makes f(K_n) = 0 automatic.) Only H-fixed graphs with <= E edges enter, so this is cheap.
Usage: nm_iso_small.py n all|cand [EMAX]   all = every subgroup of every Sylow subgroup; cand = candidates."""
import sys, itertools
import pynauty
from nm_ladder import primes_upto, young_sylow_candidates, cyclic_candidates, group_elements, edge_orbits
from nm_exhaustive import subgroups
n, mode = int(sys.argv[1]), sys.argv[2]
EMAX = int(sys.argv[3]) if len(sys.argv) > 3 else n * (n - 1) // 2 - 1
def cert(es):
    adj = {v: [] for v in range(n)}
    for a, b in es: adj[a].append(b); adj[b].append(a)
    return pynauty.certificate(pynauty.Graph(n, adjacency_dict=adj))
def value(p, H):
    orbs, Ee, _ = edge_orbits(n, list(H))
    orbs = sorted(orbs, key=len)
    # grow the budget one edge at a time and stop at the first E where 0 is reachable
    empty = cert([]); reach = {1 % p}
    if 0 in reach: return 0
    seen = set()
    for E in range(1, EMAX + 1):
        cnt = {}
        def rec(i, es, sz):
            if sz == E:
                c = cert(es); cnt[c] = cnt.get(c, 0) + (-1 if sz % 2 else 1); return
            for j in range(i, len(orbs)):
                if sz + len(orbs[j]) > E: break
                rec(j + 1, es + [Ee[k] for k in orbs[j]], sz + len(orbs[j]))
        rec(0, [], 0)
        for c, r in cnt.items():   # classes of exactly E edges are new at this budget
            reach |= {(x + r) % p for x in reach}
        if 0 in reach: return E
    return None   # not reachable within EMAX
groups = []
for p in primes_upto(n):
    if mode == "all":
        name, gens = max(young_sylow_candidates(n, p), key=lambda c: len(group_elements(n, c[1])))
        for H in subgroups(n, gens):
            if len(H) > 1: groups.append((p, "", list(H)))
    else:
        for name, gens in cyclic_candidates(n, p) + young_sylow_candidates(n, p):
            groups.append((p, name, list(group_elements(n, gens))))
worst = []
for p, name, H in groups:
    v = value(p, H)
    orbs, _, _ = edge_orbits(n, H)
    worst.append((v if v is not None else 10**9, p, name, len(H), sorted(len(o) for o in orbs)[:6]))
worst.sort(reverse=True)
print(f"n={n} {mode}: {len(groups)} groups, EMAX={EMAX}; largest per-group iso values:")
for w in worst[:6]: print("  ", ("> EMAX" if w[0] == 10**9 else w[0]), "p=%d" % w[1], w[2], "order", w[3], "least orbits", w[4])
