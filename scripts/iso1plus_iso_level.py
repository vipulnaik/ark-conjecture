#!/usr/bin/env python3
"""iso1plus_iso_level.py -- threshold-beyond-mu.md §6.3a: per-group m*_{N*} against m*_iso (level 1+).
Usage: iso1plus_iso_level.py n samples seed.  Samples subgroups of S_n, computes N* exactly, the
isomorphism classes of orbitals (networkx), and both least budgets by CP-SAT with chi = 1.
"""
import itertools, random, sys, networkx as nx
from ortools.sat.python import cp_model
import ortools_quiet  # noqa: F401  (stops OR-Tools' per-call deprecation flood; see the module)
def compose(a,b): return tuple(a[b[i]] for i in range(len(a)))
def gen(gens,n):
    G={tuple(range(n))};f=list(G)
    while f:
        nw=[]
        for g in f:
            for h in gens:
                k=compose(h,g)
                if k not in G: G.add(k); nw.append(k)
        f=nw
    return frozenset(G)
def orbitals(G,n):
    seen=set();orbs=[]
    for p in itertools.combinations(range(n),2):
        p=frozenset(p)
        if p in seen: continue
        o=frozenset(frozenset(g[x] for x in p) for g in G); seen|=o; orbs.append(o)
    return orbs
def nstar_actions(orbs,n,allp):
    S={o:i for i,o in enumerate(orbs)}; acts=set()
    for s in allp:
        im=[]
        for o in orbs:
            x=frozenset(frozenset(s[v] for v in p) for p in o)
            if x not in S: break
            im.append(S[x])
        else: acts.add(tuple(im))
    return acts
def iso_classes(orbs,n):
    gs=[nx.Graph([tuple(p) for p in o]) for o in orbs]
    cls=list(range(len(orbs)))
    for i in range(len(orbs)):
        for j in range(i):
            if cls[j]==j and len(orbs[i])==len(orbs[j]) and nx.is_isomorphic(gs[i],gs[j]): cls[i]=j; break
    return cls
def least_B(orbs,acts,cls):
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
                if T in Fs: m.add(x[S]==x[T])
                else: m.add(x[S]==0)
        if cls is not None:
            for i in range(t):
                j=cls[i]
                if j!=i: m.add(x[(i,)]==x[(j,)]) if (i,) in Fs and (j,) in Fs else None
                # isomorphic orbitals have equal size, so both singletons are in F together
        m.add(sum((1 if len(S)%2 else -1)*x[S] for S in F)==1)
        s=cp_model.CpSolver(); s.parameters.max_time_in_seconds=20
        if s.solve(m) in (cp_model.OPTIMAL,cp_model.FEASIBLE): return B
    return None
n=int(sys.argv[1]); N=int(sys.argv[2]); random.seed(int(sys.argv[3]) if len(sys.argv)>3 else 0)
allp=list(itertools.permutations(range(n))); seen=set(); found=0; tried=0; stats=[]
cands=[[a] for a in random.sample(allp,min(len(allp),3000))]+[[random.choice(allp),random.choice(allp)] for _ in range(N)]
for gens in cands:
    G=gen(gens,n)
    if G in seen or len(G)==1: continue
    seen.add(G)
    orbs=orbitals(G,n)
    if len(orbs)>9: continue
    cls=iso_classes(orbs,n)
    acts=nstar_actions(orbs,n,allp)
    # do N*-types already realise the iso classes?
    isopairs={(i,cls[i]) for i in range(len(orbs)) if cls[i]!=i}
    gap=[(i,j) for (i,j) in isopairs if not any(a[j]==i for a in acts)]
    if not gap: continue
    tried+=1
    b1=least_B(orbs,acts,None); b2=least_B(orbs,acts,cls)
    trans=len({g[0] for g in G})==n
    stats.append((b1,b2,trans,len(G),tuple(sorted(len(o) for o in orbs)),gens))
sep=[x for x in stats if x[0]!=x[1]]
print("n",n,"groups",len(seen),"with iso-but-not-N* pairs",tried,"separating",len(sep))
from collections import Counter
print(" (m*_N*, m*_iso) counts:",sorted(Counter((a,b) for a,b,*_ in sep).items()))
print(" transitive separating:",[x[:5] for x in sep if x[2]])
best=max(sep,key=lambda x:x[0],default=None); print(" largest m*_N* among separating:",best)
