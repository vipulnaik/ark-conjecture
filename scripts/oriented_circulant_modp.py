"""Ternary oriented evasiveness at prime n = p via W mod p.
W(P) = sum_{D in P} (-2)^{#absent pairs}. Non-evasive => W = 0 (integer). Z_p orbits have size 1 or p and W is
orbit-constant, so W(P) = sum over circulant D in P (mod p), and a circulant D with a absent classes has weight
(-2)^{p a} = (-2)^a mod p. A circulant D is S subset of Z_p^* with S cap -S empty; the fixed set Q = P cap circulants is a
down-set (in the S-poset), contains the empty set, excludes |S| = (p-1)/2, and is invariant under multipliers Z_p^*.
If every such Q has W_p(Q) != 0 mod p, the ternary oriented conjecture holds at n = p."""
import itertools, sys, os
EMBED=os.environ.get('EMBED')=='1'
def run(p):
    h=(p-1)//2; units=range(1,p)
    # configurations: for each class c in 1..h, state 0/+1/-1 (S contains c or -c)
    confs=list(itertools.product((0,1,-1),repeat=h))
    def toS(cf): return frozenset((c if s==1 else p-c) for c,s in zip(range(1,h+1),cf) if s)
    def fromS(S):
        cf=[0]*h
        for d in S:
            if d<=h: cf[d-1]=1
            else: cf[p-d-1]=-1
        return tuple(cf)
    orbit={}; reps=[]
    for cf in confs:
        if cf in orbit: continue
        S=toS(cf); o=len(reps); reps.append(cf)
        for m in units: orbit[fromS(frozenset(m*d%p for d in S))]=o
    K=len(reps); size=[0]*K
    for cf in confs: size[orbit[cf]]+=1
    nz=lambda o: sum(1 for x in reps[o] if x)
    below=[set() for _ in range(K)]
    for cf in confs:
        for i in range(h):
            if cf[i]: e=list(cf); e[i]=0; below[orbit[cf]].add(orbit[tuple(e)])
    if EMBED:
        # realizable Q: P's circulant part is closed under embedding C -> (some isomorphic copy of) D, not just arc deletion
        import networkx as nx
        from networkx.algorithms import isomorphism as iso
        def dg(cf):
            g=nx.DiGraph(); g.add_nodes_from(range(p))
            for d in toS(cf):
                for x in range(p): g.add_edge(x,(x+d)%p)
            return g
        G=[dg(r) for r in reps]
        for a in range(K):
            for b in range(K):
                if a!=b and nz(a)<nz(b) and b not in below[a]:
                    if iso.DiGraphMatcher(G[b],G[a]).subgraph_is_monomorphic(): below[b].add(a)
    wt=[size[o]*pow(-2,h-nz(o),p)%p for o in range(K)]
    order=sorted(range(K),key=nz); top={o for o in range(K) if nz(o)==h}; e0=orbit[tuple([0]*h)]
    cnt=[0,0]  # total, W==0 mod p
    bad=[]
    def rec(i,inc,W):
        if i==K:
            cnt[0]+=1
            if W%p==0:
                cnt[1]+=1
                if len(bad)<3: bad.append(sorted(inc))
            return
        o=order[i]
        if o==e0:
            inc.add(o); rec(i+1,inc,W+wt[o]); inc.discard(o); return
        rec(i+1,inc,W)
        if o not in top and below[o]<=inc:
            inc.add(o); rec(i+1,inc,W+wt[o]); inc.discard(o)
    rec(0,set(),0)
    print(f"p={p}: {K} multiplier-orbits of circulant orientations; {cnt[0]} admissible Q; {cnt[1]} with W = 0 mod p",
          "" if not bad else [[reps[o] for o in b] for b in bad[:1]])
for p in map(int,sys.argv[1:]): run(p)
