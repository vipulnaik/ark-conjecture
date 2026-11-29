#!/usr/bin/env python3
"""n_vs_nstar_search.py -- where N(Gamma) and N*(Gamma) act differently on Gamma's orbitals
(threshold-beyond-mu.md §1.4, "two versions of level 1").

For a permutation group Gamma on n points, N*(Gamma) is the set of permutations carrying every
orbital (orbit on unordered pairs) onto an orbital, and N(Gamma) the normaliser.  Both act on
the set of orbitals; this script compares the two images.

Modes:
  search      sampled subgroups of S_n, n = 3..6 (cyclic and 2-generated), prints each
              (|Gamma|, transitive, orbital sizes, |image of N*|, |image of N|) class that separates;
  example9    S_3 x C_3 on Z/3 x Z/3 (S_3 on the first coordinate, C_3 translating the
              second): transitive, orbitals 9, 9, 18; N* swaps the two 9s, N does not;
  example6    S_3 x C_3 on two blocks of 3: orbitals 3, 3, 9; the same.
Brute force over S_n: example9 takes about a minute.
"""
import itertools, random, sys

def compose(a, b): return tuple(a[b[i]] for i in range(len(a)))
def inv(g):
    r = [0] * len(g)
    for i, x in enumerate(g): r[x] = i
    return tuple(r)
def gen_group(gens, n):
    G = {tuple(range(n))}; frontier = list(G)
    while frontier:
        new = []
        for g in frontier:
            for h in gens:
                k = compose(h, g)
                if k not in G: G.add(k); new.append(k)
        frontier = new
    return frozenset(G)
def orbitals(G, n):
    seen = set(); orbs = []
    for p in itertools.combinations(range(n), 2):
        p = frozenset(p)
        if p in seen: continue
        o = frozenset(frozenset(g[x] for x in p) for g in G)
        seen |= o; orbs.append(o)
    return orbs
def img(s, o): return frozenset(frozenset(s[x] for x in p) for p in o)
def images(G, n):
    orbs = orbitals(G, n); S = set(orbs); ns = set(); no = set()
    for s in itertools.permutations(range(n)):
        im = [img(s, o) for o in orbs]
        if all(x in S for x in im):
            act = tuple(orbs.index(x) for x in im); ns.add(act)
            si = inv(s)
            if all(compose(compose(s, g), si) in G for g in G): no.add(act)
    return orbs, ns, no
def report(name, G, n):
    orbs, ns, no = images(G, n)
    print(f"{name}: |G| = {len(G)}, transitive {len({g[0] for g in G}) == n}, orbital sizes "
          f"{[len(o) for o in orbs]}, image of N* {sorted(ns)}, image of N {sorted(no)}")

mode = sys.argv[1] if len(sys.argv) > 1 else 'example6'
if mode == 'example9':
    pts = [(a, b) for a in range(3) for b in range(3)]; ix = {p: i for i, p in enumerate(pts)}
    P = lambda f: tuple(ix[f(p)] for p in pts)
    G = gen_group([P(lambda p: ((p[0] + 1) % 3, p[1])), P(lambda p: ((-p[0]) % 3, p[1])),
                   P(lambda p: (p[0], (p[1] + 1) % 3))], 9)
    report("S3 x C3 on 9 points", G, 9)
elif mode == 'example6':
    G = gen_group([(1, 2, 0, 3, 4, 5), (1, 0, 2, 3, 4, 5), (0, 1, 2, 4, 5, 3)], 6)
    report("S3 x C3 on 3 + 3 points", G, 6)
else:
    seen = set()
    for n in range(3, 7):
        allp = list(itertools.permutations(range(n))); random.seed(1)
        cands = [[a] for a in allp] + [[random.choice(allp), random.choice(allp)]
                                       for _ in range(40000 if n == 6 else 5000)]
        hits = set()
        for gens in cands:
            G = gen_group(gens, n)
            if G in seen: continue
            seen.add(G)
            orbs, ns, no = images(G, n)
            if ns != no:
                key = (n, len(G), len({g[0] for g in G}) == n, tuple(sorted(len(o) for o in orbs)), len(ns), len(no))
                if key not in hits: hits.add(key); print(key, gens, flush=True)
        print(f"n = {n}: {sum(1 for G in seen if len(next(iter(G))) == n)} subgroups sampled", flush=True)
