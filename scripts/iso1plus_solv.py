#!/usr/bin/env python3
"""iso1plus_solv.py -- §6.3a, Lemma L numerically: random subgroups of AGL(1,b) wr AGL(1,m), transitive
ones tested for all orbitals pairwise isomorphic (pynauty certificates).
"""
import itertools, random, sys
from pynauty import Graph, certificate
def compose(a,b): return tuple(a[b[i]] for i in range(len(a)))
def inv(g):
    r=[0]*len(g)
    for i,x in enumerate(g): r[x]=i
    return tuple(r)
def gen(gens,n,cap=200000):
    G={tuple(range(n))};f=list(G)
    while f:
        nw=[]
        for g in f:
            for h in gens:
                k=compose(h,g)
                if k not in G:
                    G.add(k); nw.append(k)
                    if len(G)>cap: return None
        f=nw
    return G
def cert(n,edges):
    adj={i:[] for i in range(n)}
    for a,b in edges: adj[a].append(b)
    return certificate(Graph(n,adjacency_dict=adj))
# affine group on GF(p) or GF(4) as permutation generators
def agl1(q):
    if q==4:
        mul=[[0,0,0,0],[0,1,2,3],[0,2,3,1],[0,3,1,2]]
        return [tuple(x^1 for x in range(4)), tuple(mul[2][x] for x in range(4))]
    g=next(r for r in range(2,q) if all(pow(r,(q-1)//d,q)!=1 for d in range(2,q) if (q-1)%d==0 and d>1)) if q>2 else 1
    return [tuple((x+1)%q for x in range(q))]+([tuple((g*x)%q for x in range(q))] if q>2 else [])
def wreath(inner,m,outer):
    # inner acts on b points, outer on m blocks; degree m*b
    b=len(inner[0]); n=m*b; gens=[]
    for h in inner:   # act on first block only
        gens.append(tuple(h[x] if x<b else x for x in range(b))+tuple(range(b,n)))
    for o in outer:
        gens.append(tuple(o[i//b]*b+i%b for i in range(n)))
    return gens
def rand_elem(W,steps=30):
    g=tuple(range(len(W[0])))
    for _ in range(steps): g=compose(random.choice(W),g)
    return g
random.seed(7)
cases=[(3,2),(2,3),(5,2),(2,5),(7,2),(2,7),(5,3),(3,5),(4,3),(3,4),(3,7),(7,3),(5,4),(4,5)]
tot=0; trans=0; found=0
for (b,m) in cases:
    W=wreath(agl1(b),m,agl1(m)); n=b*m
    for _ in range(400):
        k=random.choice([1,2,2,3])
        G=gen([rand_elem(W) for _ in range(k)],n)
        if G is None: continue
        tot+=1
        if len({g[0] for g in G})<n: continue
        trans+=1
        done=set(); orbs=[]
        for p in itertools.combinations(range(n),2):
            p=frozenset(p)
            if p in done: continue
            o={frozenset(g[x] for x in p) for g in G}; done|=o; orbs.append(o)
        if len(orbs)<2: continue
        if len({cert(n,[tuple(e) for e in o]) for o in orbs})==1:
            found+=1; print("ALL ORBITALS ISOMORPHIC: degree",n,"|G|",len(G),"orbital sizes",[len(o) for o in orbs],flush=True)
print("groups",tot,"transitive",trans,"all-isomorphic",found)
