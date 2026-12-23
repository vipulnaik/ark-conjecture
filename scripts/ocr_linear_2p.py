#!/usr/bin/env python3
"""ocr_linear_2p.py -- the n = 6 linear certificate's four groups, generalised to n = 2p
(burnside-ring-view.md §7.1a).  The groups: the regular cyclic group Z/2p; C2 wr Cp on p pairs; Cp wr C2 on
two blocks of p; the regular dihedral group D_2p (p matching orbits and (p-1)/2 orbits of size 2p).  All four
are p-by-cyclic.  For each budget B the script tests whether the four mark equations
sum_C s_H(C) x_C = 1 (classes C with at most B edges, nauty certificates) have a rational solution; the least
such B is a lower bound for M*_OCR(2p), since dropping groups only relaxes the system.
Result: 9, 15, 21, 33 at n = 6, 10, 14, 22, i.e. 3p.  Above mu*(2p) only at n = 6.
usage: python3 ocr_linear_2p.py    (needs pynauty; a few seconds)
"""
import itertools, sys
from fractions import Fraction
import pynauty
def frank(rows):
    M=[[Fraction(x) for x in r] for r in rows]; rk=0
    for c in range(len(M[0]) if M else 0):
        p=next((i for i in range(rk,len(M)) if M[i][c]!=0),None)
        if p is None: continue
        M[rk],M[p]=M[p],M[rk]
        for i in range(len(M)):
            if i!=rk and M[i][c]!=0:
                f=M[i][c]/M[rk][c]; M[i]=[a-f*b for a,b in zip(M[i],M[rk])]
        rk+=1
    return rk
def group_closure(gens,n):
    e=tuple(range(n)); S={e}; fr=[e]
    while fr:
        nf=[]
        for x in fr:
            for g in gens:
                y=tuple(g[x[i]] for i in range(n))
                if y not in S: S.add(y); nf.append(y)
        fr=nf
    return S
def edge_orbits(gens,n):
    E=list(itertools.combinations(range(n),2)); seen=set(); out=[]
    for ed in E:
        if ed in seen: continue
        orb={ed}; st=[ed]
        while st:
            a,b=st.pop()
            for g in gens:
                x=tuple(sorted((g[a],g[b])))
                if x not in orb: orb.add(x); st.append(x)
        seen|=orb; out.append(frozenset(orb))
    return out
def cert(edges,n):
    adj={i:[] for i in range(n)}
    for a,b in edges: adj[a].append(b); adj[b].append(a)
    return pynauty.certificate(pynauty.Graph(n,adjacency_dict=adj))
def groups(p):
    n=2*p
    cyc=tuple((i+1)%n for i in range(n))                                  # Z/2p regular
    # C2 wr Cp on pairs {2i,2i+1}
    swap0=tuple((1 if i==0 else 0 if i==1 else i) for i in range(n))
    rotp=tuple((i+2)%n for i in range(n))
    # Cp wr C2 on blocks {0..p-1},{p..2p-1}
    t1=tuple(((i+1)%p if i<p else i) for i in range(n))
    sw=tuple((i+p)%n for i in range(n))
    # regular D_2p: elements (r^k s^e), acting on itself by left multiplication; label r^k s^e -> k + p*e
    def lmul_r(x): k,e=x%p,x//p; return ((k+1)%p)+p*e
    def lmul_s(x): k,e=x%p,x//p; return ((-k)%p)+p*(1-e)
    r=tuple(lmul_r(x) for x in range(n)); s=tuple(lmul_s(x) for x in range(n))
    return {"Z/2p":[cyc],"C2 wr Cp":[swap0,rotp],"Cp wr C2":[t1,sw],"D_2p reg":[r,s]}
for p in (3,5,7,11):
    n=2*p; G=groups(p)
    data={}; classes={}; esz={}
    for name,gens in G.items():
        orbs=edge_orbits(gens,n); vals={}
        for k in range(1,len(orbs)+1):
            for S in itertools.combinations(orbs,k):
                ed=[x for o in S for x in o]
                if len(ed)>=n*(n-1)//2: continue
                c=cert(ed,n); classes.setdefault(c,len(classes)); esz[classes[c]]=len(ed)
                vals[classes[c]]=vals.get(classes[c],0)+(-1)**(k-1)
        data[name]=(vals,sorted(len(o) for o in orbs),len(group_closure(gens,n)))
    names=list(G)
    thr=None
    for B in range(1,n*(n-1)//2):
        cols=[c for c in esz if esz[c]<=B]
        A=[[data[nm][0].get(c,0) for c in cols] for nm in names]
        if cols and frank(A)==frank([r+[1] for r in A]): thr=B; break
        if not cols: continue
    mu={3:6,5:20,7:42,11:110}[p]
    print(f"n = {n}: orders {[data[nm][2] for nm in names]}, edge orbits {[data[nm][1] for nm in names]}")
    print(f"   four-group linear threshold = {thr}  (so M*_OCR({n}) >= {thr});  mu* = {mu};  p^2 = {p*p}")
