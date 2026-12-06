#!/usr/bin/env python3
"""ocr_collapse_explore.py -- try to collapse a property's complex, by several greedy strategies, and describe where
each gets stuck.  A run that reaches a single vertex is a collapse (so the complex is collapsible); runs that get stuck
prove nothing by themselves, since collapses are not confluent.  Alongside, the sound non-collapsibility
certificate of ocr_noncollapsible.py (an over-approximation of the removable faces).
Strategies: 'random' (three seeds); with --ordered also 'high' (largest free faces first) and 'low' (smallest first),
which re-sort after every move and are much slower.
usage: python3 ocr_collapse_explore.py SOLUTIONS.jsonl S|A INDEX [INDEX ...] [--ordered]   (pairs, n = 6)
prints one JSON line per index."""
import json, sys, itertools, random, collections

N = 6; X = list(itertools.combinations(range(N), 2)); idx = {x: i for i, x in enumerate(X)}
sols = [json.loads(l) for l in open(sys.argv[1]) if l.startswith('{')]; SYM = sys.argv[2]
def even(g): return sum(1 for i in range(N) for j in range(i + 1, N) if g[i] > g[j]) % 2 == 0
G = [g for g in itertools.permutations(range(N)) if SYM == 'S' or even(g)]

def faces_of(k):
    maxi = set()
    for M in sols[k]['maximal']:
        for g in G: maxi.add(frozenset(idx[tuple(sorted((g[a], g[b])))] for a, b in M))
    F = set()
    for M in maxi:
        for r in range(1, len(M) + 1): F.update(frozenset(c) for c in itertools.combinations(sorted(M), r))
    return F

def cofaces(F):
    cof = {f: set() for f in F}
    for f in F:
        for x in f:
            g = f - {x}
            if g: cof[g].add(f)
    return cof

def collapse(F, strategy, seed=0):
    rnd = random.Random(seed); F = set(F); cof = cofaces(F); steps = 0
    while True:
        free = [f for f in F if len(cof[f]) == 1]
        if not free: break
        if strategy == 'random': rnd.shuffle(free)
        else: free.sort(key=lambda f: (-len(f) if strategy == 'high' else len(f), rnd.random()))
        moved = False
        for f in free:
            if f not in F or len(cof[f]) != 1: continue
            (t,) = cof[f]
            for x in t:
                g = t - {x}
                if g: cof[g].discard(t)
            for x in f:
                g = f - {x}
                if g: cof[g].discard(f)
            F.discard(t); F.discard(f); del cof[t]; del cof[f]; steps += 1; moved = True
            if strategy != 'random': break          # re-sort after each move for the ordered strategies
        if not moved: break
    return F, cof

def certificate(F):
    cof = cofaces(F); U = set(); ch = True
    while ch:
        ch = False
        for f in F:
            if f in U or not cof[f]: continue
            out = [t for t in cof[f] if t not in U]
            if len(out) <= 1: U.add(f); U.update(out); ch = True
    return len(F) - len(U)

ORDERED = '--ordered' in sys.argv
for k in map(int, [a for a in sys.argv[3:] if not a.startswith('--')]):
    F = faces_of(k); res = {'i': k, 'faces': len(F), 'certified_core': certificate(F)}
    best = None
    for strat, seed in [('random', 0), ('random', 1), ('random', 2)] + ([('high', 0), ('low', 0)] if ORDERED else []):
        R, cof = collapse(F, strat, seed)
        res[f'{strat}{seed}'] = len(R)
        if best is None or len(R) < len(best[0]): best = (R, cof)
        if len(R) == 1: break
    R, cof = best
    if len(R) > 1:
        fac = [f for f in R if not cof[f]]; top = max(len(f) for f in fac)
        res['stuck_facets'] = sorted(collections.Counter(len(f) for f in fac).items())
        res['stuck_codim1_cover'] = sorted(collections.Counter(len(cof[f]) for f in R if len(f) == top - 1).items())
    res['verdict'] = 'COLLAPSIBLE' if len(R) == 1 else ('not collapsible (certified)' if res['certified_core'] else 'stuck (no certificate)')
    print(json.dumps(res), flush=True)
