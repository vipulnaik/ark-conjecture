"""ocr_truth_tables.py -- truth tables (2^m bytes each, to stdout) of properties found by ocr_small.py: the down-closure of each
listed solution's maximal members, closed under S_n or A_n.  Feeds evasive_exact.c.
usage: python3 ocr_truth_tables.py SOLUTIONS.jsonl N pairs|arcs|triples S|A i,j,k,...   (solution indices, 0-based)"""
import json, sys, itertools, numpy as np
N=int(sys.argv[2]); ACT=sys.argv[3]; SYM=sys.argv[4]; ids=[int(x) for x in sys.argv[5].split(',')]
X={'pairs':list(itertools.combinations(range(N),2)),'arcs':list(itertools.permutations(range(N),2)),'triples':list(itertools.combinations(range(N),3))}[ACT]
idx={x:i for i,x in enumerate(X)}; m=len(X); ALL=np.arange(1<<m)
def img(g,x):
    y=tuple(g[v] for v in x); return y if ACT=='arcs' else tuple(sorted(y))
G=[g for g in itertools.permutations(range(N)) if SYM=='S' or sum(1 for i in range(N) for j in range(i+1,N) if g[i]>g[j])%2==0]
sols=[json.loads(l) for l in open(sys.argv[1]) if l.startswith('{')]
for i in ids:
    masks={sum(1<<idx[img(g,tuple(e))] for e in M) for M in sols[i]['maximal'] for g in G}
    f=np.zeros(1<<m,dtype=np.uint8)
    for M in masks: f |= ((ALL & ~M)==0)
    sys.stdout.buffer.write(f.tobytes())
