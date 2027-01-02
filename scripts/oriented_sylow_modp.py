"""Congruence rung for the oriented model at general n and odd p, via the Sylow p-subgroup S and its normaliser N.
W(P) = W(P^S) mod p, and a fixed configuration with a absent classes has weight (-2)^a mod p (orbit sizes are
powers of p). P^S is an N-invariant down-set of fixed configurations containing the empty graph and no fixed
tournament. If every such Q has W(Q) != 0 mod p, every strictly nontrivial property at n is evasive.
Over-approximates Q (only arc-deletion closure), which is safe for a proof. Usage: python3 oriented_sylow_modp.py n p"""
import itertools,sys,os
EMBED=os.environ.get('EMBED')=='1'
from oriented_mu_plain import sylow_gens
n,p=int(sys.argv[1]),int(sys.argv[2])
S=sylow_gens(n,p)
def closure(gens):
    G={tuple(range(n))}; st=[tuple(range(n))]
    while st:
        x=st.pop()
        for g in gens:
            y=tuple(g[x[i]] for i in range(n))
            if y not in G: G.add(y); st.append(y)
    return G
Sgrp=closure(S)
# arc orbits of S
arcorb={}; orbs=[]
for a in range(n):
    for b in range(n):
        if a!=b and (a,b) not in arcorb:
            o=frozenset((g[a],g[b]) for g in Sgrp); k=len(orbs); orbs.append(o)
            for x in o: arcorb[x]=k
rev={k:arcorb[next((b,a) for a,b in [next(iter(o))])] for k,o in enumerate(orbs)}
assert all(rev[k]!=k for k in rev)   # odd p: no self-paired orbit
classes=[]; seen=set()
for k in range(len(orbs)):
    if k not in seen: classes.append((k,rev[k])); seen|={k,rev[k]}
r=len(classes)
# normaliser: permutations g with g S g^-1 = S (check on generators)
Sset=Sgrp; N=[]
for g in itertools.permutations(range(n)):
    ginv=[0]*n
    for i,x in enumerate(g): ginv[x]=i
    if all(tuple(g[s[ginv[i]]] for i in range(n)) in Sset for s in S): N.append(g)
# action of N on orbits, hence on configurations (tuple over classes: 0, 1 = first orbit, 2 = reverse)
def act(g,cf):
    out=[0]*r
    for c,(o1,o2) in enumerate(classes):
        if cf[c]==0: continue
        o=o1 if cf[c]==1 else o2
        a,b=next(iter(orbs[o])); img=arcorb[(g[a],g[b])]
        for c2,(u,v) in enumerate(classes):
            if img==u: out[c2]=1
            elif img==v: out[c2]=2
    return tuple(out)
# generators of N suffice for orbit computation: take a small generating subset greedily
Ngens=[]; H={tuple(range(n))}
for g in N:
    if g not in H:
        Ngens.append(g); H=closure(Ngens)
        if len(H)==len(N): break
confs=list(itertools.product((0,1,2),repeat=r))
orb={}; reps=[]
for cf in confs:
    if cf in orb: continue
    o=len(reps); reps.append(cf); st=[cf]; orb[cf]=o
    while st:
        x=st.pop()
        for g in Ngens:
            y=act(g,x)
            if y not in orb: orb[y]=o; st.append(y)
K=len(reps); size=[0]*K
for cf in confs: size[orb[cf]]+=1
nz=lambda o: sum(1 for x in reps[o] if x)
below=[set() for _ in range(K)]
for cf in confs:
    for i in range(r):
        if cf[i]: e=list(cf); e[i]=0; below[orb[cf]].add(orb[tuple(e)])
if EMBED:
    # realizable fixed sets are closed under embedding (a fixed configuration isomorphic to a subgraph of a member)
    import networkx as nx
    from networkx.algorithms import isomorphism as iso
    def dg(cf):
        g=nx.DiGraph(); g.add_nodes_from(range(n))
        for c,(o1,o2) in enumerate(classes):
            if cf[c]: g.add_edges_from(orbs[o1 if cf[c]==1 else o2])
        return g
    G=[dg(x) for x in reps]
    for a in range(K):
        for b in range(K):
            if a!=b and nz(a)<nz(b) and a not in below[b] and iso.DiGraphMatcher(G[b],G[a]).subgraph_is_monomorphic():
                below[b].add(a)
wt=[size[o]*pow(-2,r-nz(o),p)%p for o in range(K)]
order=sorted(range(K),key=nz); top={o for o in range(K) if nz(o)==r}; e0=orb[tuple([0]*r)]
cnt=[0,0]
def rec(i,inc,W):
    if i==K:
        cnt[0]+=1; cnt[1]+=(W%p==0); return
    o=order[i]
    if o==e0: inc.add(o); rec(i+1,inc,W+wt[o]); inc.discard(o); return
    rec(i+1,inc,W)
    if o not in top and below[o]<=inc:
        inc.add(o); rec(i+1,inc,W+wt[o]); inc.discard(o)
rec(0,set(),0)
print(f"n={n} p={p}: |S|={len(Sgrp)}, |N|={len(N)}, r={r} classes, {K} N-orbits of fixed configurations; {cnt[0]} admissible Q, {cnt[1]} with W = 0 mod p",
      "=> EVASIVE at n" if cnt[1]==0 else "")
