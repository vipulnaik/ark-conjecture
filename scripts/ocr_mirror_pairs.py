"""ocr_mirror_pairs.py -- mirror pairing of chiral solutions: the odd permutation (0 1) maps each A_n-invariant property to another;
mirror images have isomorphic complexes.  Writes a JSON list mirror[i] (i itself for S_n-invariant ones).  pairs, n = 6.
usage: python3 ocr_mirror_pairs.py SOLUTIONS.jsonl OUT.json"""
import json, itertools, numpy as np
N=6; X=list(itertools.combinations(range(N),2)); m=15; idx={x:i for i,x in enumerate(X)}
def even(g): return sum(1 for i in range(N) for j in range(i+1,N) if g[i]>g[j])%2==0
ALL=np.arange(1<<m)
def image(g):
    o=np.zeros_like(ALL)
    for i,(a,b) in enumerate(X): o|=((ALL>>i)&1)<<idx[tuple(sorted((g[a],g[b])))]
    return o
A=[g for g in itertools.permutations(range(N)) if even(g)]
lab=np.min(np.stack([image(g) for g in A]),axis=0)       # A6 class label = min image
odd=image([1,0,2,3,4,5])
sols=[json.loads(l) for l in open(__import__('sys').argv[1]) if l.startswith('{')]
def classes(s):
    reps=[sum(1<<idx[tuple(e)] for e in M) for M in s['maximal']]
    inP=np.zeros(1<<m,bool)
    for r in reps: inP|=(ALL & ~r)==0
    # close under A6: a set is in P iff its class is hit
    hit=np.unique(lab[inP]); return frozenset(hit.tolist())
key={}
cl=[classes(s) for s in sols]
idxof={c:i for i,c in enumerate(cl)}
mir=[]
for i,c in enumerate(cl):
    members=np.isin(lab,list(c))
    mc=frozenset(np.unique(lab[odd[members]]).tolist())
    mir.append(idxof.get(mc,-1))
json.dump(mir,open(__import__('sys').argv[2],'w'))
print("self-mirror:", sum(1 for i,j in enumerate(mir) if i==j), "pairs:", sum(1 for i,j in enumerate(mir) if j>i), "unmatched:", mir.count(-1))
