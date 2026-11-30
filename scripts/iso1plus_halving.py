#!/usr/bin/env python3
"""iso1plus_halving.py -- §6.3a: orbits whose intra-orbit orbitals are pairwise isomorphic but not
all N*-equivalent (fixed-point-free sampled subgroups of S_n).  Usage: n samples.
"""
import sys
src=open(__file__.replace(__file__.split('/')[-1],'iso1plus_iso_level.py')).read().split("n=int(sys.argv[1])")[0]
exec(src)
n=int(sys.argv[1]); N=int(sys.argv[2]); random.seed(5)
allp=list(itertools.permutations(range(n))); seen=set(); hits=0; checked=0
cands=[[a] for a in allp]+[[random.choice(allp),random.choice(allp)] for _ in range(N)]
for gens in cands:
    G=gen(gens,n)
    if G in seen: continue
    seen.add(G)
    if any(all(g[x]==x for g in G) for x in range(n)): continue   # fixed-point-free only
    orbs=orbitals(G,n)
    vorbs={frozenset(g[x] for g in G) for x in range(n)}
    cls=None; acts=None
    for O in vorbs:
        intra=[i for i,o in enumerate(orbs) if all(p<=O for p in o)]
        if len(intra)<2: continue
        if cls is None: cls=iso_classes(orbs,n)
        if len({cls[i] for i in intra})!=1: continue
        checked+=1
        if acts is None: acts=nstar_actions(orbs,n,allp)
        reach={intra[0]}|{a[intra[0]] for a in acts}
        if not set(intra)<=reach:
            hits+=1; print("all intra orbitals of an orbit isomorphic, not N*-equivalent:",len(G),[len(o) for o in orbs],"orbit",sorted(O),gens,flush=True)
print("n",n,"groups",len(seen),"orbits with >=2 pairwise-isomorphic intra orbitals",checked,"not N*-transitive",hits)
