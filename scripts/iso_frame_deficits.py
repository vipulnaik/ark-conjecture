#!/usr/bin/env python3
"""iso_frame_deficits.py -- what the spanning part of a property containing Iso_n must supply, group by group.

Iso_n is the complex of graphs on [n] with an isolated vertex (Sub(K_{n-1} + K_1); a wedge of n - 1 spheres S^{n-3}).
For an Oliver class H, an H-invariant graph with isolated vertex v has the whole H-orbit of v isolated, so Iso_n^H is the
union, over vertex orbits O, of the full simplices of H-invariant graphs on [n] - O.  These intersect in the simplices for
unions of orbits, nonempty while at least two vertices remain, so by the nerve lemma
    chi(Iso_n^H) = sum over nonempty sets S of vertex orbits with |union S| <= n - 2 of (-1)^(|S| + 1).
A property P containing Iso_n satisfies H's condition iff the spanning H-invariant members contribute
    d_H = 1 - chi(Iso_n^H)          (exactly, or mod each top prime),
their contribution being sum over spanning H-invariant G in P of (-1)^(#H-orbitals in G + 1).
With --check FILE (ocr_small.py solutions at n <= 7, pairs), it also counts chi(Iso^H) directly for each group, and the
spanning contribution of each solution that contains Iso, to confirm the formula.
usage: python3 iso_frame_deficits.py GROUPFILE N [--check SOLUTIONS.jsonl S|A]"""
import sys, json, itertools, collections

GF, N = sys.argv[1], int(sys.argv[2])
rows = []
for line in open(GF):
    o, ex, qs, gl = line.strip().split('|')
    gens = [g + list(range(len(g), N)) for g in json.loads(gl)]
    par = list(range(N))
    def f(a):
        while par[a] != a: par[a] = par[par[a]]; a = par[a]
        return a
    for g in gens:
        for v in range(N): par[f(v)] = f(g[v])
    orbs = collections.Counter(f(v) for v in range(N)); sizes = list(orbs.values())
    chi = 0
    for r in range(1, len(sizes) + 1):
        for S in itertools.combinations(sizes, r):
            if sum(S) <= N - 2: chi += 1 if r % 2 else -1
    rows.append((int(o), ex == 'true', json.loads(qs), gens, sorted(sizes), chi))

def show():
    hist = collections.Counter((('exact' if ex else 'mod ' + ','.join(map(str, qs))), 1 - chi) for o, ex, qs, g, s, chi in rows)
    print(f"n={N}: {len(rows)} Oliver classes; deficits d_H = 1 - chi(Iso^H) by reading:")
    for (rd, d), k in sorted(hist.items()): print(f"   {rd:>12}  d = {d:>4}: {k} classes")
show()

if '--check' in sys.argv:
    F, SYM = sys.argv[sys.argv.index('--check') + 1], sys.argv[sys.argv.index('--check') + 2]
    X = list(itertools.combinations(range(N), 2)); m = len(X); idx = {x: i for i, x in enumerate(X)}
    def iso(mask): return any(all(not (mask >> idx[tuple(sorted((v, w)))] & 1) for w in range(N) if w != v) for v in range(N))
    G = [g for g in itertools.permutations(range(N)) if SYM == 'S' or sum(1 for i in range(N) for j in range(i + 1, N) if g[i] > g[j]) % 2 == 0]
    orbitals = []
    for o, ex, qs, gens, s, chi in rows:
        par = list(range(m))
        def f(a):
            while par[a] != a: par[a] = par[par[a]]; a = par[a]
            return a
        for g in gens:
            for i, (a, b) in enumerate(X): par[f(i)] = f(idx[tuple(sorted((g[a], g[b])))])
        ob = collections.defaultdict(int)
        for i in range(m): ob[f(i)] |= 1 << i
        orbitals.append(list(ob.values()))
    # chi(Iso^H) directly
    bad = 0
    for (o, ex, qs, gens, s, chi), obs in zip(rows, orbitals):
        c = sum((1 if r % 2 else -1) for r in range(1, len(obs) + 1) for F_ in itertools.combinations(obs, r) if iso(sum(F_)))
        bad += c != chi
    print(f"direct count of chi(Iso^H) agrees with the nerve formula for {len(rows) - bad} of {len(rows)} classes")
    sols = [json.loads(l) for l in open(F) if l.startswith('{')]
    ok = tot = 0
    for s in sols:
        maxi = {sum(1 << idx[tuple(sorted((g[a], g[b])))] for a, b in M) for M in s['maximal'] for g in G}
        inP = lambda x: any(x & ~M == 0 for M in maxi)
        if not inP(sum(1 << idx[(a, b)] for a, b in itertools.combinations(range(N - 1), 2))): continue
        tot += 1; good = True
        for (o, ex, qs, gens, sz, chi), obs in zip(rows, orbitals):
            sp = sum((1 if r % 2 else -1) for r in range(1, len(obs) + 1) for F_ in itertools.combinations(obs, r)
                     if not iso(sum(F_)) and inP(sum(F_)))
            d = 1 - chi
            good &= (sp == d) if ex else all((sp - d) % q == 0 for q in qs)
        ok += good
    print(f"solutions containing Iso: {tot}; spanning contribution meets every deficit in {ok}")
