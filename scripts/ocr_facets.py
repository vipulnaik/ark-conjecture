"""ocr_facets.py -- facets of a property from ocr_small.py, as a GAP assignment F := [...] (vertices 1..|X|), for simpcomp:
  LoadPackage("simpcomp");; Read("f.g");; K := SCFromFacets(F);; SCHomology(K);  and  SCFundamentalGroup(SCFromFacets(SCSkel(K, 2)));
usage: python3 ocr_facets.py SOLUTIONS.jsonl INDEX S|A > f.g   (pairs only, n = 6)"""
import json, sys, itertools
N=6; X=list(itertools.combinations(range(N),2)); idx={x:i for i,x in enumerate(X)}
sols=[json.loads(l) for l in open(sys.argv[1]) if l.startswith('{')]; s=sols[int(sys.argv[2])]; SYM=sys.argv[3]
G=[g for g in itertools.permutations(range(N)) if SYM=='S' or sum(1 for i in range(N) for j in range(i+1,N) if g[i]>g[j])%2==0]
maxi=set()
for M in s['maximal']:
    for g in G: maxi.add(tuple(sorted(idx[tuple(sorted((g[a],g[b])))]+1 for a,b in M)))
# keep inclusion-maximal only
L=sorted(maxi,key=len,reverse=True); fac=[]
for f in L:
    if not any(set(f)<=set(h) for h in fac): fac.append(f)
print("F := " + json.dumps([list(f) for f in fac]) + ";;")
