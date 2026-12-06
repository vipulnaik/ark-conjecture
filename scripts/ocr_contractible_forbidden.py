"""ocr_contractible_forbidden.py -- for the contractible chiral graph properties at n = 6: minimal forbidden graphs (minimal
non-members) and the spanning classes common to all.  Same arguments as ocr_contractible_structure.py."""
import json, itertools, numpy as np, collections, networkx as nx, gzip
N=6; X=list(itertools.combinations(range(N),2)); m=15; idx={x:i for i,x in enumerate(X)}
def even(g): return sum(1 for i in range(N) for j in range(i+1,N) if g[i]>g[j])%2==0
ALL=np.arange(1<<m)
def image(g):
    o=np.zeros_like(ALL)
    for i,(a,b) in enumerate(X): o|=((ALL>>i)&1)<<idx[tuple(sorted((g[a],g[b])))]
    return o
A=[g for g in itertools.permutations(range(N)) if even(g)]
lab=np.min(np.stack([image(g) for g in A]),axis=0)
labS=np.minimum(lab, lab[image([1,0,2,3,4,5])])
import sys
op=lambda f: gzip.open(f,'rt') if f.endswith('.gz') else open(f)
sols=[json.loads(l) for l in op(sys.argv[1]) if l.startswith('{')]
mir=json.load(op(sys.argv[2])); reps=json.load(op(sys.argv[3]))
allc=sorted(set(reps)|{mir[i] for i in reps})
pc=lambda c: bin(c).count('1')
def members(s):
    inP=np.zeros(1<<m,bool)
    reps_=[sum(1<<idx[tuple(e)] for e in M) for M in s['maximal']]   # class reps; closure by A6-class labels below
    for r in reps_: inP|=(ALL & ~r)==0
    cl=np.unique(lab[inP]); return np.isin(lab,cl)
def desc(c):
    g=nx.Graph(); g.add_nodes_from(range(N)); g.add_edges_from(X[i] for i in range(m) if c>>i&1)
    split=(labS==labS[c]).sum()!=(lab==c).sum()
    return f"{pc(c)}e deg{''.join(map(str,sorted((d for _,d in g.degree()),reverse=True)))} tri{sum(nx.triangles(g).values())//3}{'*' if split else ''}"
forb=collections.Counter(); per=[]
for i in allc:
    inP=members(sols[i])
    # minimal non-members: not in P, all one-edge deletions in P
    cand=np.unique(lab[~inP]); mins=[]
    for c in cand:
        c=int(c)
        if all(inP[c & ~(1<<b)] for b in range(m) if c>>b&1): mins.append(c)
    per.append(len(mins)); forb.update(mins)
print("minimal forbidden classes per property:", collections.Counter(per).most_common(8))
print("forbidden classes occurring, by frequency (out of", len(allc),"):")
for c,k in forb.most_common(40): print("  ",k, desc(c))
Cs=[set(np.unique(lab[members(sols[i])]).tolist()) for i in allc]
core=set.intersection(*Cs)
iso=lambda c: any(all(not (c>>idx[tuple(sorted((v,w)))] & 1) for w in range(N) if w!=v) for v in range(N))
spc=[c for c in core if not iso(c)]
print("spanning core classes:"); [print("  ",desc(c)) for c in sorted(spc,key=pc)]
