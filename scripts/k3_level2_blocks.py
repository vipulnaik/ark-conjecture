#!/usr/bin/env python3
"""Level 2 for an isolated foreign block at arity k = 3 (threshold-beyond-mu.md §8.2).

For Gamma = Z/r x| C_t acting on r points, with top prime q:
  - computes Gamma's orbits on triples and their normaliser types (multipliers in F_r^x);
  - tests isomorphism between orbits of *different* types by exhaustive backtracking
    (vertex-transitivity lets 0 -> 0), with a positive control on same-type pairs;
  - reports whether whole isomorphism classes of smallest-size orbits have a total count
    = 1 (mod q).  If so, the down-closure of those orbits is a level-2 property with chi = 1
    at budget = smallest orbit: at that budget two orbits never fit together, and an orbit of
    the same size embeds only by being isomorphic.  Since chi(empty) = 0, the smallest orbit is
    also a lower bound, so level 2 equals level 1 for the isolated block.

Standard library only; about a minute.
"""
import itertools, collections, sys
sys.setrecursionlimit(10000)

def prim_root(r):
    ps = [p for p in range(2, r) if (r - 1) % p == 0 and all(p % k for k in range(2, p))]
    return next(g for g in range(2, r) if all(pow(g, (r - 1) // p, r) != 1 for p in ps))

def build(r, t):
    h = pow(prim_root(r), (r - 1) // t, r)
    tw = [pow(h, i, r) for i in range(t)]
    seen, orbs = set(), []
    for T in itertools.combinations(range(r), 3):
        if T in seen: continue
        O = {tuple(sorted((u * x + s) % r for x in T)) for s in range(r) for u in tw}
        seen |= O; orbs.append(frozenset(O))
    idx = {T: i for i, O in enumerate(orbs) for T in O}
    par = list(range(len(orbs)))
    def f(a):
        while par[a] != a: a = par[a]
        return a
    for i, O in enumerate(orbs):
        T = next(iter(O))
        for u in range(1, r):
            par[f(i)] = f(idx[tuple(sorted(u * x % r for x in T))])
    types = collections.defaultdict(list)
    for i in range(len(orbs)): types[f(i)].append(i)
    return orbs, list(types.values())

def isomorphic(O1, O2, r):
    E2 = set(O2)
    def inc(E):
        d = collections.defaultdict(set)
        for a, b, c in E: d[(a, b)].add(c); d[(a, c)].add(b); d[(b, c)].add(a)
        return d
    i1, i2 = inc(O1), inc(E2)
    cod = lambda d, x, y: d.get((min(x, y), max(x, y)), set())
    m, used = {0: 0}, {0}
    def ok(v, w):
        for x, y in m.items():
            if len(cod(i1, v, x)) != len(cod(i2, w, y)): return False
            for z in cod(i1, v, x):
                if z in m and tuple(sorted((w, y, m[z]))) not in E2: return False
        return True
    def bt(v):
        if v == r: return True
        for w in range(r):
            if w not in used and ok(v, w):
                m[v] = w; used.add(w)
                if bt(v + 1): return True
                del m[v]; used.discard(w)
        return False
    return bt(1)

for r, t, q in [(23, 11, 11), (29, 7, 7), (13, 3, 3)]:
    orbs, types = build(r, t)
    s = min(len(O) for O in orbs)
    small = [ty for ty in types if len(orbs[ty[0]]) == s]
    ctrl = all(isomorphic(orbs[ty[0]], orbs[ty[1]], r) for ty in types if len(ty) > 1)
    cross = [isomorphic(orbs[a[0]], orbs[b[0]], r) for a, b in itertools.combinations(small, 2)]
    sizes = [len(ty) for ty in small]
    hits = [[sizes[i] for i in S] for k in range(1, len(sizes) + 1)
            for S in itertools.combinations(range(len(sizes)), k) if sum(sizes[i] for i in S) % q == 1]
    print(f"Z/{r} x| C_{t}, q = {q}: {len(orbs)} orbits on triples, types {sorted(len(ty) for ty in types)}; "
          f"smallest orbit {s}, its types {sizes}; same-type control ISO: {ctrl}; "
          f"cross-type pairs isomorphic: {sum(cross)} of {len(cross)}; "
          f"whole-class choices with count = 1 mod q: {len(hits)}, e.g. {hits[0] if hits else None} "
          f"=> level 2 = {s if hits else '> ' + str(s)}")
