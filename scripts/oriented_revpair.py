"""Reverse-pair construction for the oriented capped rungs. Take a least arc orbit O of the best odd Sylow subgroup
(size mu*_or(n)), and P = all oriented graphs isomorphic to a subgraph of O or of its reverse O^rev. Report W(P)
exactly and mod every odd prime p <= n; also the single-orbit P (O alone), and the n = 4 global witnesses.
Usage: python3 oriented_revpair.py 4 5 6 7"""
import itertools,sys,math
from oriented_mu_plain import sylow_gens
def orbits_arcs(n,gens):
    seen=set(); out=[]
    for a in range(n):
        for b in range(n):
            if a==b or (a,b) in seen: continue
            orb={(a,b)}; st=[(a,b)]
            while st:
                x=st.pop()
                for g in gens:
                    y=(g[x[0]],g[x[1]])
                    if y not in orb: orb.add(y); st.append(y)
            seen|=orb; out.append(frozenset(orb))
    return out
def canon(n,A,perms):
    return min(tuple(sorted((p[a],p[b]) for a,b in A)) for p in perms)
def W_of(n,gens_list):
    perms=list(itertools.permutations(range(n))); m=n*(n-1)//2
    cls={}
    for G in gens_list:
        G=sorted(G)
        for k in range(len(G)+1):
            for S in itertools.combinations(G,k):
                c=canon(n,S,perms)
                if c not in cls:
                    imgs={tuple(sorted((p[a],p[b]) for a,b in c)) for p in perms}
                    cls[c]=len(imgs)
    return sum(sz*(-2)**(m-len(c)) for c,sz in cls.items()), len(cls)
def oddprimes(n): return [p for p in range(3,n+1,2) if all(p%q for q in range(3,p))]
for n in map(int,sys.argv[1:]):
    best=None
    for p in oddprimes(n):
        orbs=[o for o in orbits_arcs(n,sylow_gens(n,p))]
        o=min(orbs,key=len)
        if best is None or len(o)>len(best[1]): best=(p,o)
    p0,O=best; Orev=frozenset((b,a) for a,b in O)
    for name,gl in (('O alone',[O]),('O and O^rev',[O,Orev])):
        W,k=W_of(n,gl)
        print(f"n={n} p={p0} |O|={len(O)} {name}: {k} classes, W={W}, residues",{p:W%p for p in oddprimes(n)})
