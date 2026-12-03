#!/usr/bin/env python3
"""directed_2p_orbitals.py -- the orbits on ARCS of the three groups U1, U2, U3 of burnside-ring-view.md 7.5 on
{0,1} x Z_p (directed-graph-properties.md 7).  Each orbit is labelled size, w/x (inside a class / across), and
2/1 (closed under reversal or not).  usage: python3 directed_2p_orbitals.py"""
import itertools, sys
def closure(gens, n):
    G={tuple(range(n))}; fr=list(G)
    while fr:
        x=fr.pop()
        for g in gens:
            y=tuple(g[x[i]] for i in range(n))
            if y not in G: G.add(y); fr.append(y)
    return G
def arc_orbits(G, n):
    seen=set(); out=[]
    for a in itertools.permutations(range(n),2):
        if a in seen: continue
        o={(g[a[0]],g[a[1]]) for g in G}; seen|=o; out.append(o)
    return out
def prim(p):
    for g in range(2,p):
        if len({pow(g,k,p) for k in range(1,p)})==p-1: return g
def two_p(p):
    n=2*p; pt=lambda e,x:(e%2)*p+(x%p); lam=prim(p)
    mk=lambda f:[f(i//p,i%p) for i in range(n)]
    U1=[mk(lambda e,x:pt(e,x+1)), mk(lambda e,x:pt(e+1,x)), mk(lambda e,x:pt(e,lam*lam*x))]
    U2=[mk(lambda e,x:pt(e,x+1) if e==0 else pt(e,x)), mk(lambda e,x:pt(e,x+1) if e==1 else pt(e,x)), mk(lambda e,x:pt(e+1,lam*x))]
    U3=[mk(lambda e,x:pt(e,x+1)), mk(lambda e,x:pt(e+1,x) if x==0 else pt(e,x))]
    for nm,gens in [('U1',U1),('U2',U2),('U3',U3)]:
        G=closure(gens,n); orbs=arc_orbits(G,n)
        def kind(o):
            within=all(a//p==b//p for a,b in o); twoway=all((b,a) in o for a,b in o)
            return f"{len(o)}{'w' if within else 'x'}{'2' if twoway else '1'}"
        print(p, nm, len(G), sorted(kind(o) for o in orbs))
for p in [3,5,7]: two_p(p)
