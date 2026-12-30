#!/usr/bin/env python3
"""iso1plus_step4.py -- §6.3a, Step 4: transitive groups on m blocks of b with pairwise-isomorphic
intra-block orbitals not N*-equivalent (N* by nauty), with exact m*_{N*} and m*_iso.
"""
import itertools, random, sys
from pynauty import Graph, certificate, autgrp
exec(open(__file__.replace(__file__.split('/')[-1],'iso1plus_solv.py')).read().split("random.seed(7)")[0])
def orbitals(G,n):
    done=set();orbs=[]
    for p in itertools.combinations(range(n),2):
        p=frozenset(p)
        if p in done: continue
        o={frozenset(g[x] for x in p) for g in G}; done|=o; orbs.append(o)
    return orbs
def nstar_types(orbs,n):
    pairs=[frozenset(p) for p in itertools.combinations(range(n),2)]; pid={p:n+i for i,p in enumerate(pairs)}
    N=n+len(pairs)+len(orbs); adj={i:[] for i in range(N)}
    for p in pairs:
        a,b=tuple(p); adj[pid[p]]+= [a,b]
    for j,o in enumerate(orbs):
        v=n+len(pairs)+j; adj[v]=[pid[p] for p in o]
    g=Graph(N,adjacency_dict=adj,vertex_coloring=[set(range(n)),set(range(n,n+len(pairs))),set(range(n+len(pairs),N))])
    _,_,_,orbit,_=autgrp(g)
    base=n+len(pairs); return [orbit[base+j] for j in range(len(orbs))]
random.seed(11); hits=0; tested=0
if False:
    for (b,m) in [(3,2),(5,2),(7,2),(4,3),(5,3),(4,2),(8,2),(9,2),(3,4)]:
        inner=agl1(b) if b in (3,5,7,4) else None
        if inner is None: continue
        W=wreath(inner,m,[tuple((i+1)%m for i in range(m))] if m>2 else [(1,0)])
        n=b*m
        for _ in range(600):
            G=gen([rand_elem(W) for _ in range(random.choice([1,2,3]))],n)
            if G is None or len({g[0] for g in G})<n: continue
            orbs=orbitals(G,n)
            blocks=[set(range(i*b,(i+1)*b)) for i in range(m)]
            intra=[i for i,o in enumerate(orbs) if all(any(p<=B for B in blocks) for p in o)]
            if len(intra)<2: continue
            certs={cert(n,[tuple(e) for e in orbs[i]]) for i in intra}
            if len(certs)!=1: continue
            tested+=1
            ty=nstar_types(orbs,n)
            if len({ty[i] for i in intra})>1:
                hits+=1; print("STEP4 GAP CANDIDATE n",n,"b",b,"|G|",len(G),"orbitals",[len(o) for o in orbs],"intra",intra,"types",ty,flush=True)
    print("transitive groups with >=2 pairwise-isomorphic intra-block orbitals:",tested,"of which not N*-equivalent:",hits)

# exact values for the candidates
from ortools.sat.python import cp_model
import ortools_quiet  # noqa: F401  (stops OR-Tools' per-call deprecation flood; see the module)
def nstar_acts(orbs,n):
    pairs=[frozenset(p) for p in itertools.combinations(range(n),2)]; pid={p:n+i for i,p in enumerate(pairs)}
    N=n+len(pairs)+len(orbs); adj={i:[] for i in range(N)}
    for p in pairs:
        a,b=tuple(p); adj[pid[p]]+=[a,b]
    for j,o in enumerate(orbs): adj[n+len(pairs)+j]=[pid[p] for p in o]
    g=Graph(N,adjacency_dict=adj,vertex_coloring=[set(range(n)),set(range(n,n+len(pairs))),set(range(n+len(pairs),N))])
    gens,_,_,_,_=autgrp(g); base=n+len(pairs)
    return [tuple(gg[base+j]-base for j in range(len(orbs))) for gg in gens]
def least(orbs,acts,cls):
    t=len(orbs); sz=[len(o) for o in orbs]
    faces=[S for r in range(1,t+1) for S in itertools.combinations(range(t),r)]
    tot={S:sum(sz[i] for i in S) for S in faces}
    for B in sorted(set(tot.values())):
        F=[S for S in faces if tot[S]<=B]; Fs=set(F)
        m=cp_model.CpModel(); x={S:m.new_bool_var('') for S in F}
        for S in F:
            for i in range(len(S)):
                T=S[:i]+S[i+1:]
                if T: m.add(x[S]<=x[T])
            for a in acts:
                T=tuple(sorted(a[i] for i in S))
                m.add(x[S]==x[T]) if T in Fs else m.add(x[S]==0)
        if cls:
            for i in range(t):
                for j in range(t):
                    if cls[i]==cls[j] and i<j and (i,) in Fs and (j,) in Fs: m.add(x[(i,)]==x[(j,)])
        m.add(sum((1 if len(S)%2 else -1)*x[S] for S in F)==1)
        s=cp_model.CpSolver(); s.parameters.max_time_in_seconds=30
        if s.solve(m) in (cp_model.OPTIMAL,cp_model.FEASIBLE): return B
random.seed(11); seenc=set()
for (b,m) in [(4,3),(4,2)]:
    W=wreath(agl1(b),m,[tuple((i+1)%m for i in range(m))] if m>2 else [(1,0)]); n=b*m
    for _ in range(600):
        G=gen([rand_elem(W) for _ in range(random.choice([1,2,3]))],n)
        if G is None or len({g[0] for g in G})<n: continue
        orbs=orbitals(G,n)
        key=(len(G),tuple(sorted(len(o) for o in orbs)))
        cl=[cert(n,[tuple(e) for e in o]) for o in orbs]
        acts=nstar_acts(orbs,n)
        b1=least(orbs,acts,None); b2=least(orbs,acts,cl)
        if b1!=b2 and key not in seenc:
            seenc.add(key); print("n",n,"|G|",len(G),"orbitals",[len(o) for o in orbs],"m*_N*",b1,"m*_iso",b2,"C(n,2)",n*(n-1)//2,flush=True)
